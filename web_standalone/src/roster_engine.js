// Nizam Standalone v2 — Official Roster Engine Core (Rows, Blocks, Summary, Pagination, WhatsApp)
window.NizamRoster = (() => {
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  const PRINT_PREFS_KEY = 'roster_print_prefs_v1';
  const DEFAULT_PRINT_PREFS = {
    style: 'verticalBlock',
    includeSummaryInPrint: false, // Flutter Print_Area rule: trailing info/summary rows excluded from print
    fitSinglePage: true,          // Auto-tighten font slightly when list is just above 1-page capacity
  };

  function getPrintPrefs() {
    const st = window.NizamStore;
    if (!st || !st.getJsonPref) return { ...DEFAULT_PRINT_PREFS };
    const raw = st.getJsonPref(PRINT_PREFS_KEY, null);
    const safe = (raw && typeof raw === 'object' && !Array.isArray(raw)) ? raw : {};
    return { ...DEFAULT_PRINT_PREFS, ...safe };
  }

  function savePrintPrefs(patch) {
    const next = { ...getPrintPrefs(), ...patch };
    window.NizamStore?.setJsonPref?.(PRINT_PREFS_KEY, next);
    return next;
  }

  function resolveTitleMeta(state, actIds, { dateIso = null } = {}) {
    const idSet = new Set((actIds || []).map(Number));
    const allActs = (state?.tables?.activities || []).filter((a) => idSet.has(Number(a.id)));
    const dateActs = dateIso ? allActs.filter((a) => a.tarih === dateIso) : [];
    const scope = dateActs.length ? dateActs : allActs;
    if (!scope.length) return { bolge: '', gorevSekli: '' };

    const bolgeSet = new Set(scope.map((a) => String(a.bolge || '').trim()).filter(Boolean));
    const gorevSet = new Set(scope.map((a) => String(a.gorevSekli || '').trim()).filter(Boolean));
    let bolge = bolgeSet.size === 1 ? [...bolgeSet][0] : '';
    let gorevSekli = gorevSet.size === 1 ? [...gorevSet][0] : '';

    if (!bolgeSet.size && !gorevSet.size) {
      const inh = window.NizamStore?.findInheritedTitleMeta?.(scope[0].faaliyetAdi, scope[0].tarih);
      if (inh) {
        bolge = inh.bolge || '';
        gorevSekli = inh.gorevSekli || '';
      }
    }
    return { bolge, gorevSekli };
  }

  function formatOfficialTitle(dateIso, timeRange, meta = null) {
    const tr = timeRange && timeRange.trim() ? ` (${timeRange.trim()} SAATLERİ ARASI)` : '';
    const part = [meta?.bolge, meta?.gorevSekli].map((s) => String(s || '').trim()).filter(Boolean).join(' ');
    const up = part ? DOM.upperTr(part) : '';
    const act = up ? (/FAAL[İI]YET/.test(up) ? up : `${up} FAALİYETİ`) : I18N.OFFICIAL.defaultActivityName;
    return `${(window.NizamStore?.getUnitName?.() || I18N.OFFICIAL.unitName)} ${DOM.fmtDateTr(dateIso)} TARİHİ${tr} ${act} PERSONEL İSİM LİSTESİ`;
  }

  function buildRosterRows(state, activityIds, { combinedUnit = false, rankOrdered = false, assignmentFilter = null } = {}) {
    const sqMap = new Map(state.tables.squads.map((s) => [s.id, s]));
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const idSet = new Set(activityIds);

    const pooled = state.tables.assignments.filter((a) =>
      idSet.has(a.faaliyetId) &&
      a.durum === 'onaylandi' &&
      DOM.isOperationalDuty(a.gorevVeyaIzin) &&
      (!assignmentFilter || assignmentFilter(a))
    );
    const ordered = DOM.orderAssignmentsForExport(pooled, sqMap, pMap);

    const seen = new Set();
    const rows = [];
    for (const a of ordered) {
      const p = pMap.get(a.personelId);
      if (!p || p.aktif === false || p.isDemo) continue;
      if (seen.has(a.personelId)) continue;
      seen.add(a.personelId);
      const sqName = a.gorevTimAdi || sqMap.get(a.gorevTimId)?.timAdi || sqMap.get(p.timId)?.timAdi || '';
      const groupCode = DOM.getDutyGroupCode(a.gorevVeyaIzin);
      rows.push({
        sNu: rows.length + 1,
        personelId: p.id,
        birligi: combinedUnit ? (window.NizamStore?.getSubUnitName?.() || I18N.OFFICIAL.defaultMemberUnit) : DOM.getRosterBirlikName(a.gorevVeyaIzin, sqName, p.birlik),
        rutbe: p.rutbe,
        adSoyad: p.adSoyad,
        diger: combinedUnit ? '' : DOM.getDigerCellText(a.gorevVeyaIzin, a.aciklama),
        duty: a.gorevVeyaIzin,
        groupCode,
      });
    }
    if (rankOrdered) {
      rows.sort((a, b) => DOM.getRankWeight(a.rutbe) - DOM.getRankWeight(b.rutbe));
      rows.forEach((r, i) => { r.sNu = i + 1; });
    }
    return rows;
  }

  function isSpecialDuty(r) { return r.groupCode === 'HAZIR_KITA' || r.groupCode === 'GULUSKUR'; }
  function normLbl(s) { return String(s || '').trim().toUpperCase().replace(/İ/g, 'I').replace(/\s+/g, ' '); }
  function sameUnit(a, b) { return a.groupCode === b.groupCode && normLbl(a.birligi) === normLbl(b.birligi); }
  function sameDuty(a, b) { return a.groupCode === b.groupCode && normLbl(a.diger) === normLbl(b.diger); }

  function computeBlocks(rows, pred) {
    const blocks = new Array(rows.length);
    for (let first = 0; first < rows.length;) {
      let last = first;
      while (last + 1 < rows.length && pred(rows[first], rows[last + 1])) last++;
      const b = { first, last };
      for (let i = first; i <= last; i++) blocks[i] = b;
      first = last + 1;
    }
    return blocks;
  }

  function bucketCounts(list) {
    const c = { sb: 0, asb: 0, uzmj: 0, uzmc: 0, er: 0, total: list.length };
    const map = { officer: 'sb', nco: 'asb', specialistGendarmerie: 'uzmj', specialistSergeant: 'uzmc', enlisted: 'er' };
    for (const r of list) c[map[DOM.getRankBucket(r.rutbe)] || 'er']++;
    return c;
  }

  function computeRankSummary(rows) {
    return {
      hazirKita: bucketCounts(rows.filter((r) => r.groupCode === 'HAZIR_KITA')),
      guluskur: bucketCounts(rows.filter((r) => r.groupCode === 'GULUSKUR')),
      diger: bucketCounts(rows.filter((r) => r.groupCode !== 'HAZIR_KITA' && r.groupCode !== 'GULUSKUR')),
    };
  }

  function formatBucketLines(c) {
    const lines = [];
    if (c.sb) lines.push(`SB. ${c.sb}`);
    if (c.asb) lines.push(`ASB. ${c.asb}`);
    if (c.uzmj) lines.push(`UZM.J. ${c.uzmj}`);
    if (c.uzmc) lines.push(`J.UZM.ÇVŞ. ${c.uzmc}`);
    if (c.er) lines.push(`ER/SÖZ.ER ${c.er}`);
    lines.push(`Toplam ${c.total}`);
    return lines;
  }

  function paginateRows(rows, { includeSignatures = false, includeSummaryInPrint = false, fitSinglePage = true, forExcel = false } = {}) {
    if (!rows.length) return { pages: [[]], compact: false, breaks: [] };
    const closingReserve = includeSignatures ? 8 : (includeSummaryInPrint ? 9 : 0);
    const maxPerPage = forExcel ? 46 : 72;
    const singlePageCap = fitSinglePage
      ? ((forExcel ? 48 : 74) - closingReserve)
      : ((forExcel ? 44 : 60) - closingReserve);
    const minTail = 5;
    const closingKeep = includeSignatures && rows.length > 1 ? 2 : 1;

    if (rows.length <= singlePageCap) {
      return { pages: [rows], compact: rows.length > (forExcel ? 40 : 58) - closingReserve, breaks: [] };
    }

    const unitBlocks = computeBlocks(rows, sameUnit);
    const dutyBlocks = computeBlocks(rows, sameDuty);
    const insideMerge = new Set();
    for (let i = 1; i < rows.length; i++) {
      if (unitBlocks[i].first < i || (isSpecialDuty(rows[i]) && dutyBlocks[i].first < i)) insideMerge.add(i);
    }

    const pages = [];
    const breaks = [];
    let start = 0;
    while (start < rows.length) {
      const rem = rows.length - start;
      if (rem <= maxPerPage - closingReserve) {
        pages.push(rows.slice(start));
        break;
      }
      const stop = Math.max(start + 1, rows.length - closingKeep);
      let end = Math.min(start + maxPerPage, stop);
      for (let cand = end; cand >= Math.max(start + 20, end - 5); cand--) {
        if (!insideMerge.has(cand)) { end = cand; break; }
      }
      if (rows.length - end < minTail && rem <= (maxPerPage * 2 - closingReserve)) {
        const ideal = start + Math.ceil(rem / 2);
        const minCand = Math.max(start + 1, rows.length - (maxPerPage - closingReserve));
        const maxCand = Math.min(rows.length - 1, start + maxPerPage);
        let split = null;
        const maxSpan = Math.max(ideal - minCand, maxCand - ideal);
        for (let offset = 0; offset <= maxSpan; offset++) {
          const c1 = ideal - offset;
          if (c1 >= minCand && c1 <= maxCand && !insideMerge.has(c1)) { split = c1; break; }
          const c2 = ideal + offset;
          if (offset > 0 && c2 >= minCand && c2 <= maxCand && !insideMerge.has(c2)) { split = c2; break; }
        }
        if (split === null && ideal >= minCand && ideal <= maxCand) split = ideal;
        if (split !== null) {
          pages.push(rows.slice(start, split));
          breaks.push(split);
          pages.push(rows.slice(split));
          break;
        }
      }
      pages.push(rows.slice(start, end));
      breaks.push(end);
      start = end;
    }
    return { pages, compact: true, breaks };
  }

  function generateWhatsAppText({ title, rows }) {
    const padR = (s, n) => String(s || '').padEnd(n, ' ');
    return [
      '==============================================', title,
      '==============================================',
      'S.NU | BİRLİĞİ          | RÜTBE        | ADI SOYADI            | DİĞER',
      '----------------------------------------------------------------------',
      ...rows.map((r) => `${padR(r.sNu, 4)} | ${padR(r.birligi, 16)} | ${padR(r.rutbe, 12)} | ${padR(r.adSoyad, 21)} | ${r.diger || ''}`),
      '==============================================',
    ].join('\n');
  }

  function printStyleOptionsHtml(selectedStyle) {
    const opts = [
      ['verticalBlock', 'Stil 1: Dikey Blok Mimarisi'],
      ['smartPageChunk', 'Stil 2: Akıllı Sayfa Kırılımı'],
      ['headerBand', 'Stil 3: Askeri Şerit Başlık'],
    ];
    return opts.map(([v, l]) => `<option value="${v}" ${selectedStyle === v ? 'selected' : ''}>${l}</option>`).join('');
  }

  return {
    getPrintPrefs, savePrintPrefs, printStyleOptionsHtml,
    resolveTitleMeta, formatOfficialTitle, buildRosterRows, computeBlocks,
    isSpecialDuty, sameUnit, sameDuty, computeRankSummary, formatBucketLines,
    paginateRows, generateWhatsAppText,
  };
})();
