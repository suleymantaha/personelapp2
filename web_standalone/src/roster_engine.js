// Nizam Standalone v2 — Official Roster Engine (Rows, Pagination, Single & Batch A4 Print, WhatsApp)
window.NizamRoster = (() => {
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  const PRINT_PREFS_KEY = 'roster_print_prefs_v1';
  const DEFAULT_PRINT_PREFS = {
    style: 'verticalBlock',
    includeSummaryInPrint: false, // Flutter Print_Area rule: trailing info/summary rows excluded from print
    includeFooterInfo: false,     // Clean official sheet without "Nizam ile hazırlandı" clutter
    fitSinglePage: true,          // Auto-fit up to ~40 rows onto 1 A4 page (no 1-2 row spillover)
  };

  function getPrintPrefs() {
    const st = window.NizamStore;
    if (!st || !st.getJsonPref) return { ...DEFAULT_PRINT_PREFS };
    return { ...DEFAULT_PRINT_PREFS, ...(st.getJsonPref(PRINT_PREFS_KEY, DEFAULT_PRINT_PREFS) || {}) };
  }

  function savePrintPrefs(patch) {
    const next = { ...getPrintPrefs(), ...patch };
    window.NizamStore?.setJsonPref?.(PRINT_PREFS_KEY, next);
    return next;
  }

  function formatOfficialTitle(dateIso, timeRange) {
    const tr = timeRange && timeRange.trim() ? ` (${timeRange.trim()} SAATLERİ ARASI)` : '';
    return `${I18N.OFFICIAL.unitName} ${DOM.fmtDateTr(dateIso)} TARİHİ${tr} ${I18N.OFFICIAL.defaultActivityName} PERSONEL İSİM LİSTESİ`;
  }

  function buildRosterRows(state, activityIds, { combinedUnit = false, rankOrdered = false } = {}) {
    const sqMap = new Map(state.tables.squads.map((s) => [s.id, s]));
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const idSet = new Set(activityIds);

    // Exact Flutter rule (DailyBatchRosterService + ActivityArchiveScreen):
    // Pool ALL approved operational assignments across all selected cards FIRST,
    // then sort the combined pool together via orderAssignmentsForExport!
    const pooled = state.tables.assignments.filter((a) =>
      idSet.has(a.faaliyetId) &&
      a.durum === 'onaylandi' &&
      DOM.isOperationalDuty(a.gorevVeyaIzin)
    );
    const ordered = DOM.orderAssignmentsForExport(pooled, sqMap, pMap);

    const seen = new Set();
    const rows = [];
    for (const a of ordered) {
      if (seen.has(a.personelId)) continue;
      seen.add(a.personelId);
      const p = pMap.get(a.personelId);
      if (!p) continue;
      const sqName = a.gorevTimAdi || sqMap.get(a.gorevTimId)?.timAdi || sqMap.get(p.timId)?.timAdi || '';
      const groupCode = DOM.getDutyGroupCode(a.gorevVeyaIzin);
      rows.push({
        sNu: rows.length + 1,
        personelId: p.id,
        birligi: combinedUnit ? I18N.OFFICIAL.defaultMemberUnit : DOM.getRosterBirlikName(a.gorevVeyaIzin, sqName, p.birlik),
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
    for (const r of list) {
      const w = DOM.getRankWeight(r.rutbe);
      if (w <= 70) c.sb++;
      else if (w <= 130) c.asb++;
      else if (w === 140) c.uzmj++;
      else if (w === 150) c.uzmc++;
      else c.er++;
    }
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

  // High-efficiency A4 portrait pagination (no wasted bottom space, no footer clutter)
  // Normal row ~4.35mm (~58 rows/page); compact row ~3.9mm (~64 rows/page).
  function paginateRows(rows, { includeSignatures = false, includeSummaryInPrint = false, fitSinglePage = true, forExcel = false } = {}) {
    if (!rows.length) return { pages: [[]], compact: false, breaks: [] };
    const closingReserve = includeSignatures ? 8 : (includeSummaryInPrint ? 9 : 0);
    const maxPerPage = forExcel ? 46 : 58;
    const singlePageCap = fitSinglePage
      ? ((forExcel ? 48 : 64) - closingReserve)
      : (maxPerPage - closingReserve);
    const minTail = 5;
    const closingKeep = includeSignatures && rows.length > 1 ? 2 : 1;

    if (rows.length <= singlePageCap) {
      return { pages: [rows], compact: rows.length > (maxPerPage - closingReserve - 4), breaks: [] };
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

      // Prefer breaking on a unit/duty block boundary within last 6 rows (keeps page >= 88% full)
      for (let cand = end; cand >= Math.max(start + 20, end - 6); cand--) {
        if (!insideMerge.has(cand)) { end = cand; break; }
      }

      // Avoid tiny final page (<5 rows): rebalance last two pages cleanly
      if (rows.length - end < minTail && rem <= (maxPerPage * 2 - closingReserve)) {
        const split = start + Math.ceil(rem / 2);
        if (split - start <= maxPerPage && (rows.length - split) <= maxPerPage - closingReserve) {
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

  function buildPageTableHtml(pageRows, { style, mergeGroups, compact }) {
    const unitBlocks = computeBlocks(pageRows, sameUnit);
    const dutyBlocks = computeBlocks(pageRows, sameDuty);

    let bodyHtml = '';
    for (let i = 0; i < pageRows.length; i++) {
      const r = pageRows[i];
      const uBlk = unitBlocks[i];
      const dBlk = dutyBlocks[i];
      const mUnit = mergeGroups ? uBlk : null;
      const mDuty = mergeGroups && isSpecialDuty(r) ? dBlk : null;
      const band = style === 'headerBand' && i === uBlk.first;
      const rowBg = band ? 'background:#E0E0E0;' : 'background:#FFFFFF;';

      const uMid = mUnit ? Math.floor((mUnit.first + mUnit.last) / 2) : i;
      const dMid = mDuty ? Math.floor((mDuty.first + mDuty.last) / 2) : i;
      const uText = (!mUnit || i === uMid) ? DOM.esc(r.birligi) : '';
      const dText = (!mDuty || i === dMid) ? DOM.esc(r.diger || '') : '';

      const uBdr = (mUnit && i < mUnit.last) ? 'border-bottom:none;' : '';
      const uTop = (mUnit && i > mUnit.first) ? 'border-top:none;' : '';
      const dBdr = (mDuty && i < mDuty.last) ? 'border-bottom:none;' : '';
      const dTop = (mDuty && i > mDuty.first) ? 'border-top:none;' : '';

      const uBold = style !== 'smartPageChunk' ? 'font-weight:700;' : '';
      const dAlign = (!isSpecialDuty(r) && (r.diger || '').trim()) ? 'text-align:left;' : 'text-align:center;';
      const dBold = isSpecialDuty(r) ? 'font-weight:700;' : '';

      bodyHtml += `<tr style="${rowBg}">
        <td style="text-align:center;">${r.sNu}</td>
        <td style="text-align:center;${uBold}${uBdr}${uTop}">${uText}</td>
        <td style="text-align:center;">${DOM.esc(r.rutbe)}</td>
        <td style="text-align:left;font-weight:700;">${DOM.esc(r.adSoyad)}</td>
        <td style="${dAlign}${dBold}${dBdr}${dTop}">${dText}</td>
      </tr>`;
    }

    return `<table class="rp-tbl ${compact ? 'rp-compact' : ''}">
      <thead>
        <tr>
          <th style="width:7%;">S. NU</th>
          <th style="width:20%;">BİRLİĞİ</th>
          <th style="width:15%;">RÜTBE</th>
          <th style="width:37%;">ADI SOYADI</th>
          <th style="width:21%;">DİĞER</th>
        </tr>
      </thead>
      <tbody>${bodyHtml}</tbody>
    </table>`;
  }

  const PRINT_CSS = `<style>
    .rp-page{font-family:Roboto,Arial,sans-serif;color:#000;box-sizing:border-box;page-break-inside:avoid;}
    .rp-break{page-break-after:always;break-after:page;}
    .rp-title{background:#E0E0E0;border:0.8px solid #333;padding:3.5px 8px;text-align:center;font-weight:700;font-size:9.8pt;margin-bottom:3px;}
    .rp-tbl{width:100%;border-collapse:collapse;font-size:8.4pt;border:0.6px solid #333;}
    .rp-tbl th{background:#D9D9D9;font-weight:700;font-size:8.6pt;border:0.6px solid #333;padding:2px 4px;text-align:center;}
    .rp-tbl td{border:0.6px solid #333;padding:1.2px 4px;vertical-align:middle;line-height:1.18;}
    .rp-tbl.rp-compact{font-size:7.8pt;}
    .rp-tbl.rp-compact th{font-size:8pt;padding:1.5px 3.5px;}
    .rp-tbl.rp-compact td{padding:0.8px 3.5px;line-height:1.12;}
  </style>`;

  function buildRosterPagesHtml(opts, isLastItem = true) {
    const prefs = getPrintPrefs();
    const {
      title, rows, signers,
      style = prefs.style,
      includeSignatures = false,
      includeSummaryInPrint = prefs.includeSummaryInPrint,
      fitSinglePage = prefs.fitSinglePage,
    } = opts;
    // Exact Flutter rule: verticalBlock merges BİRLİĞİ & HAZIR KITA/GÜLÜŞKÜR when unsigned
    const mergeGroups = !includeSignatures && style === 'verticalBlock';
    const { pages, compact } = paginateRows(rows, { includeSignatures, includeSummaryInPrint, fitSinglePage, forExcel: false });
    const totalPages = pages.length;

    let closingHtml = '';
    if (includeSignatures && signers && signers.length >= 2) {
      closingHtml = `<div style="display:flex;justify-content:space-between;margin-top:12px;">
        ${signers.map((s) => `<div style="width:42%;text-align:center;font-size:8.6pt;line-height:1.25;">
          <div style="font-weight:700;">${DOM.esc(s.title)}</div>
          <div style="height:20px;"></div>
          <div style="font-weight:700;">${DOM.esc(s.name)}</div>
          <div>${DOM.esc(s.rank)}</div>
          <div>${DOM.esc(s.role)}</div>
        </div>`).join('')}
      </div>`;
    } else if (!includeSignatures && includeSummaryInPrint) {
      const sum = computeRankSummary(rows);
      const boxes = [
        { label: 'HAZIR KITA', lines: formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: formatBucketLines(sum.diger) },
      ];
      closingHtml = `<div style="margin-top:6px;">
        <div style="font-size:8.5pt;font-weight:700;margin-bottom:3px;">Rütbe İcmali</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;">
          ${boxes.map((b) => `<div style="border:0.8px solid #333;font-size:7.8pt;">
            <div style="background:#D9D9D9;font-weight:700;text-align:center;padding:2px 4px;border-bottom:0.8px solid #333;">${b.label}</div>
            <div style="padding:3px 5px;line-height:1.25;">${b.lines.map((l, idx) => `<div style="${idx === b.lines.length - 1 ? 'font-weight:700;margin-top:2px;' : ''}">${l}</div>`).join('')}</div>
          </div>`).join('')}
        </div>
      </div>`;
    }

    return pages.map((pageRows, pIdx) => {
      const isVeryLast = isLastItem && pIdx === totalPages - 1;
      const isLastOfDoc = pIdx === totalPages - 1;
      return `<div class="rp-page${isVeryLast ? '' : ' rp-break'}">
        <div class="rp-title">${DOM.esc(title)}</div>
        ${buildPageTableHtml(pageRows, { style, mergeGroups, compact })}
        ${isLastOfDoc ? closingHtml : ''}
      </div>`;
    }).join('');
  }

  function buildPrintHtml(opts) {
    return PRINT_CSS + buildRosterPagesHtml(opts, true);
  }

  function buildBatchPrintHtml(items) {
    const valid = (items || []).filter((it) => it && it.rows && it.rows.length > 0);
    if (!valid.length) return '';
    return PRINT_CSS + valid.map((it, idx) => buildRosterPagesHtml(it, idx === valid.length - 1)).join('');
  }

  function printHtml(html, landscape = false) {
    let host = document.getElementById('print-host');
    if (!host) {
      host = document.createElement('div');
      host.id = 'print-host';
      document.body.appendChild(host);
    }
    const pageRule = landscape
      ? '<style>@page{size:A4 landscape;margin:5mm 6mm;}</style>'
      : '<style>@page{size:A4 portrait;margin:5mm 6mm;}</style>';
    host.innerHTML = pageRule + html;
    window.print();
  }

  function printOfficialRoster(opts) { printHtml(buildPrintHtml(opts), false); }
  function printBatchRosters(items) {
    const html = buildBatchPrintHtml(items);
    if (html) printHtml(html, false);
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

  return {
    getPrintPrefs, savePrintPrefs,
    formatOfficialTitle, buildRosterRows, computeBlocks,
    isSpecialDuty, sameUnit, sameDuty, computeRankSummary, formatBucketLines,
    paginateRows, buildPrintHtml, buildBatchPrintHtml,
    printHtml, printOfficialRoster, printBatchRosters, generateWhatsAppText,
  };
})();
