// Nizam Standalone v2 — Official Roster Engine (Hybrid A4 Print: Native thead Flow + DOM-Measured Vertical-Block Pagination)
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

  function formatOfficialTitle(dateIso, timeRange) {
    const tr = timeRange && timeRange.trim() ? ` (${timeRange.trim()} SAATLERİ ARASI)` : '';
    return `${I18N.OFFICIAL.unitName} ${DOM.fmtDateTr(dateIso)} TARİHİ${tr} ${I18N.OFFICIAL.defaultActivityName} PERSONEL İSİM LİSTESİ`;
  }

  function buildRosterRows(state, activityIds, { combinedUnit = false, rankOrdered = false } = {}) {
    const sqMap = new Map(state.tables.squads.map((s) => [s.id, s]));
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const idSet = new Set(activityIds);

    // Exact Flutter rule: pool ALL approved operational assignments across all selected cards first,
    // then sort together via orderAssignmentsForExport.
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

  // Fallback / Excel pagination (used by Excel RowBreaks and non-DOM environments)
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

  function buildTableHtml(rows, { title, style, mergeGroups, compact, titleInThead = false }) {
    const unitBlocks = computeBlocks(rows, sameUnit);
    const dutyBlocks = computeBlocks(rows, sameDuty);

    let bodyHtml = '';
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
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

    const titleRow = titleInThead
      ? `<tr class="rp-trow"><th colspan="5" class="rp-tcell">${DOM.esc(title)}</th></tr>`
      : '';

    return `<table class="rp-tbl ${compact ? 'rp-compact' : ''}">
      <thead>
        ${titleRow}
        <tr class="rp-hrow">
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
    .rp-doc,.rp-page{font-family:Roboto,Arial,sans-serif;color:#000;box-sizing:border-box;}
    .rp-break{page-break-after:always;break-after:page;}
    .rp-title{background:#E0E0E0;border:0.8px solid #333;padding:3.5px 8px;text-align:center;font-weight:700;font-size:9.8pt;margin-bottom:3px;}
    .rp-tbl{width:100%;border-collapse:collapse;font-size:8.4pt;border:0.6px solid #333;}
    .rp-tbl thead{display:table-header-group;}
    .rp-tbl tbody tr{break-inside:avoid;page-break-inside:avoid;}
    .rp-tbl th.rp-tcell{background:#E0E0E0;border:0.8px solid #333;padding:3.5px 8px;text-align:center;font-weight:700;font-size:9.8pt;}
    .rp-tbl tr.rp-hrow th{background:#D9D9D9;font-weight:700;font-size:8.6pt;border:0.6px solid #333;padding:2px 4px;text-align:center;}
    .rp-tbl td{border:0.6px solid #333;padding:1.2px 4px;vertical-align:middle;line-height:1.18;}
    .rp-tbl.rp-compact{font-size:7.8pt;}
    .rp-tbl.rp-compact tr.rp-hrow th{font-size:8pt;padding:1.5px 3.5px;}
    .rp-tbl.rp-compact td{padding:0.8px 3.5px;line-height:1.12;}
    .rp-closing{break-inside:avoid;page-break-inside:avoid;break-before:avoid;page-break-before:avoid;}
  </style>`;

  function buildClosingHtml({ rows, signers, includeSignatures, includeSummaryInPrint }) {
    if (includeSignatures && signers && signers.length >= 2) {
      return `<div class="rp-closing" style="display:flex;justify-content:space-between;margin-top:12px;">
        ${signers.map((s) => `<div style="width:42%;text-align:center;font-size:8.6pt;line-height:1.25;">
          <div style="font-weight:700;">${DOM.esc(s.title)}</div>
          <div style="height:20px;"></div>
          <div style="font-weight:700;">${DOM.esc(s.name)}</div>
          <div>${DOM.esc(s.rank)}</div>
          <div>${DOM.esc(s.role)}</div>
        </div>`).join('')}
      </div>`;
    }
    if (!includeSignatures && includeSummaryInPrint) {
      const sum = computeRankSummary(rows);
      const boxes = [
        { label: 'HAZIR KITA', lines: formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: formatBucketLines(sum.diger) },
      ];
      return `<div class="rp-closing" style="margin-top:6px;">
        <div style="font-size:8.5pt;font-weight:700;margin-bottom:3px;">Rütbe İcmali</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;">
          ${boxes.map((b) => `<div style="border:0.8px solid #333;font-size:7.8pt;">
            <div style="background:#D9D9D9;font-weight:700;text-align:center;padding:2px 4px;border-bottom:0.8px solid #333;">${b.label}</div>
            <div style="padding:3px 5px;line-height:1.25;">${b.lines.map((l, idx) => `<div style="${idx === b.lines.length - 1 ? 'font-weight:700;margin-top:2px;' : ''}">${l}</div>`).join('')}</div>
          </div>`).join('')}
        </div>
      </div>`;
    }
    return '';
  }

  // Real DOM pixel measurement for verticalBlock (Stil 1) so every A4 page fills 97-99% with zero bottom gap
  function measureVerticalBlockPages(rows, { title, style, compact, closingHtml }) {
    if (typeof document === 'undefined' || !document.body || typeof document.createElement !== 'function') {
      return null;
    }
    const probe = document.createElement('div');
    probe.style.cssText = 'position:fixed;left:-10000px;top:0;width:198mm;visibility:hidden;pointer-events:none;';
    probe.innerHTML = `${PRINT_CSS}
      <div id="rp-a4-ref" style="height:281mm;"></div>
      <div class="rp-page" id="rp-m-wrap">
        <div class="rp-title">${DOM.esc(title)}</div>
        ${buildTableHtml(rows, { title, style, mergeGroups: false, compact, titleInThead: false })}
        ${closingHtml}
      </div>`;
    document.body.appendChild(probe);
    try {
      const a4Px = probe.querySelector('#rp-a4-ref').getBoundingClientRect().height;
      if (!a4Px || a4Px < 200) return null;
      const titleH = probe.querySelector('.rp-title').getBoundingClientRect().height + 4;
      const theadH = probe.querySelector('thead').getBoundingClientRect().height;
      const closingEl = probe.querySelector('.rp-closing');
      const closingH = closingEl ? (closingEl.getBoundingClientRect().height + 10) : 0;
      const trNodes = probe.querySelectorAll('tbody tr');
      const rowHeights = Array.from(trNodes, (tr) => tr.getBoundingClientRect().height);
      const bodyBudget = a4Px - titleH - theadH - 2;

      const unitBlocks = computeBlocks(rows, sameUnit);
      const dutyBlocks = computeBlocks(rows, sameDuty);
      const insideMerge = new Set();
      for (let i = 1; i < rows.length; i++) {
        if (unitBlocks[i].first < i || (isSpecialDuty(rows[i]) && dutyBlocks[i].first < i)) insideMerge.add(i);
      }

      const pages = [];
      let start = 0;
      while (start < rows.length) {
        let sum = 0;
        let end = start;
        while (end < rows.length && sum + rowHeights[end] <= bodyBudget) {
          sum += rowHeights[end];
          end++;
        }
        if (end === start) end = start + 1;
        // If reached end, check whether closingHtml also fits on this page
        if (end === rows.length) {
          if (sum + closingH <= bodyBudget || rows.length - start <= 2) {
            pages.push(rows.slice(start, end));
            break;
          }
          // Pull 1-3 rows to last page with closingHtml
          let pull = end - 1;
          while (pull > start + 1 && rowHeights.slice(pull).reduce((a, b) => a + b, 0) + closingH <= bodyBudget) {
            if (end - pull >= 3) break;
            pull--;
          }
          end = Math.max(start + 1, pull);
        } else {
          // Prefer a nearby unit/duty boundary within last 4 rows (keeps page ~93-99% full)
          for (let cand = end; cand >= Math.max(start + 10, end - 4); cand--) {
            if (!insideMerge.has(cand)) { end = cand; break; }
          }
        }
        pages.push(rows.slice(start, end));
        start = end;
      }
      return pages;
    } finally {
      probe.remove();
    }
  }

  function buildRosterPagesHtml(opts, isLastItem = true) {
    const prefs = getPrintPrefs();
    const {
      title, rows, signers,
      style = prefs.style,
      includeSignatures = false,
      includeSummaryInPrint = prefs.includeSummaryInPrint,
      fitSinglePage = prefs.fitSinglePage,
    } = opts;

    const mergeGroups = !includeSignatures && style === 'verticalBlock';
    const closingHtml = buildClosingHtml({ rows, signers, includeSignatures, includeSummaryInPrint });

    // Mode 1: Native browser thead flow (full-bordered / signed / Stil 2 / Stil 3)
    // Browser fills every A4 page to the exact last millimeter (~60-75 rows/page) with zero wasted space!
    if (!mergeGroups) {
      const closingRes = includeSignatures ? 8 : (includeSummaryInPrint ? 9 : 0);
      const compact = fitSinglePage
        ? (rows.length > 56 - closingRes)
        : (rows.length > 62 - closingRes);
      return `<div class="rp-doc${isLastItem ? '' : ' rp-break'}">
        ${buildTableHtml(rows, { title, style, mergeGroups: false, compact, titleInThead: true })}
        ${closingHtml}
      </div>`;
    }

    // Mode 2: Vertical-block merged (Stil 1 unsigned) -> measure real DOM row heights for 97-99% page fill
    const compact = fitSinglePage ? rows.length > 56 : rows.length > 62;
    const measuredPages = measureVerticalBlockPages(rows, { title, style, compact, closingHtml });
    const pages = measuredPages || paginateRows(rows, { includeSignatures, includeSummaryInPrint, fitSinglePage, forExcel: false }).pages;
    const totalPages = pages.length;

    return pages.map((pageRows, pIdx) => {
      const isVeryLast = isLastItem && pIdx === totalPages - 1;
      const isLastOfDoc = pIdx === totalPages - 1;
      return `<div class="rp-page${isVeryLast ? '' : ' rp-break'}">
        <div class="rp-title">${DOM.esc(title)}</div>
        ${buildTableHtml(pageRows, { title, style, mergeGroups: true, compact, titleInThead: false })}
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
