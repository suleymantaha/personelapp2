// Nizam Standalone v2 — Roster A4 Print Engine (Universal DOM-Measured Pagination, Tail Balance, Footer)
// Ported from pdf_roster_pagination.dart, pdf_roster_document.dart & pdf_roster_styles.dart
(() => {
  const ROS = window.NizamRoster;
  const DOM = window.NizamDomain;

  const MIN_TAIL_ROWS = 5;

  const PRINT_CSS = `<style>
    #print-host .rp-doc,#print-host .rp-page,.rp-probe .rp-doc,.rp-probe .rp-page{font-family:Roboto,Arial,sans-serif;color:#000;box-sizing:border-box;}
    #print-host .rp-page{min-height:279mm;display:flex;flex-direction:column;justify-content:space-between;box-sizing:border-box;}
    #print-host .rp-page-body{flex:1 1 auto;}
    #print-host .rp-break,.rp-probe .rp-break{page-break-after:always;break-after:page;}
    #print-host .rp-title,.rp-probe .rp-title{background:#E0E0E0;border:0.6pt solid #424242;padding:5pt 6pt;text-align:center;font-weight:700;font-size:11pt;line-height:1.2;margin-bottom:5pt;}
    #print-host .rp-tbl,.rp-probe .rp-tbl{width:100%;border-collapse:collapse;table-layout:fixed;font-size:8.5pt;border:0.5pt solid #424242;}
    #print-host .rp-tbl thead,.rp-probe .rp-tbl thead{display:table-header-group;}
    #print-host .rp-tbl tbody tr,.rp-probe .rp-tbl tbody tr{break-inside:avoid;page-break-inside:avoid;}
    #print-host .rp-tbl tr.rp-hrow th,.rp-probe .rp-tbl tr.rp-hrow th{background:#D9D9D9;font-weight:700;font-size:9pt;border:0.5pt solid #424242;padding:3pt;text-align:center;}
    #print-host .rp-tbl td,.rp-probe .rp-tbl td{border-left:0.5pt solid #424242;border-right:0.5pt solid #424242;border-bottom:0.5pt solid #424242;padding:1.8pt 3pt;vertical-align:middle;line-height:1.18;word-wrap:break-word;overflow-wrap:break-word;}
    #print-host .rp-tbl.rp-compact,.rp-probe .rp-tbl.rp-compact{font-size:8.2pt;}
    #print-host .rp-tbl.rp-compact tr.rp-hrow th,.rp-probe .rp-tbl.rp-compact tr.rp-hrow th{font-size:8.6pt;padding:2pt 3pt;}
    #print-host .rp-tbl.rp-compact td,.rp-probe .rp-tbl.rp-compact td{padding:0.6pt 3pt;line-height:1.13;}
    #print-host .rp-closing,.rp-probe .rp-closing{break-inside:avoid;page-break-inside:avoid;break-before:avoid;page-break-before:avoid;}
    #print-host .rp-footer,.rp-probe .rp-footer{display:flex;justify-content:space-between;align-items:center;padding-top:4pt;font-size:7.5pt;color:#616161;}
  </style>`;

  function buildTableHtml(rows, { style, mergeGroups, compact }) {
    const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
    const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);

    let bodyHtml = '';
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const uBlk = unitBlocks[i];
      const dBlk = dutyBlocks[i];
      const mUnit = mergeGroups ? uBlk : null;
      const mDuty = mergeGroups && ROS.isSpecialDuty(r) ? dBlk : null;
      const band = style === 'headerBand' && i === uBlk.first;
      const rowBg = band ? 'background:#EEEEEE;' : 'background:#FFFFFF;';

      const uMid = mUnit ? Math.floor((mUnit.first + mUnit.last) / 2) : i;
      const dMid = mDuty ? Math.floor((mDuty.first + mDuty.last) / 2) : i;
      const rawDetail = (r.diger || '').trim();
      const detailText = (!rawDetail && !compact) ? '-' : (r.diger || '');
      const uText = (!mUnit || i === uMid) ? DOM.esc(r.birligi) : '';
      const dText = (!mDuty || i === dMid) ? DOM.esc(detailText) : '';

      const uBdr = (mUnit && i < mUnit.last) ? 'border-bottom:none;' : '';
      const dBdr = (mDuty && i < mDuty.last) ? 'border-bottom:none;' : '';

      const uBold = style !== 'smartPageChunk' ? 'font-weight:700;' : '';
      const dAlign = (!ROS.isSpecialDuty(r) && rawDetail) ? 'text-align:left;' : 'text-align:center;';
      const dBold = ROS.isSpecialDuty(r) ? 'font-weight:700;' : '';

      bodyHtml += `<tr style="${rowBg}">
        <td style="text-align:center;">${r.sNu}</td>
        <td style="text-align:center;${uBold}${uBdr}">${uText}</td>
        <td style="text-align:center;">${DOM.esc(r.rutbe)}</td>
        <td style="text-align:left;font-weight:700;">${DOM.esc(r.adSoyad)}</td>
        <td style="${dAlign}${dBold}${dBdr}">${dText}</td>
      </tr>`;
    }

    return `<table class="rp-tbl${compact ? ' rp-compact' : ''}">
      <thead>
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

  function buildClosingHtml({ rows, signers, includeSignatures, includeSummaryInPrint }) {
    if (includeSignatures && signers && signers.length >= 2) {
      return `<div class="rp-closing" style="display:flex;justify-content:space-between;margin-top:10pt;">
        ${signers.map((s) => `<div style="width:175pt;text-align:center;font-size:9pt;line-height:1.25;">
          <div style="font-weight:700;">${DOM.esc(s.title)}</div>
          <div style="height:22pt;"></div>
          <div style="font-weight:700;">${DOM.esc(s.name)}</div>
          <div>${DOM.esc(s.rank)}</div>
          <div>${DOM.esc(s.role)}</div>
        </div>`).join('')}
      </div>`;
    }
    if (!includeSignatures && includeSummaryInPrint) {
      const sum = ROS.computeRankSummary(rows);
      const boxes = [
        { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger) },
      ];
      return `<div class="rp-closing" style="margin-top:6pt;">
        <div style="font-size:9pt;font-weight:700;margin-bottom:3pt;">Rütbe İcmali</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6pt;">
          ${boxes.map((b) => `<div style="border:0.8pt solid #000;font-size:8.5pt;">
            <div style="background:#D9D9D9;font-weight:700;text-align:center;padding:4pt 5pt;border-bottom:0.8pt solid #000;">${DOM.esc(b.label)}</div>
            <div style="padding:5pt 6pt;line-height:1.28;">${b.lines.map((l, idx) => `<div style="${idx === b.lines.length - 1 ? 'font-weight:700;margin-top:3pt;' : ''}">${DOM.esc(l)}</div>`).join('')}</div>
          </div>`).join('')}
        </div>
      </div>`;
    }
    return '';
  }

  function buildFooterHtml(pageNum, totalPages, dateStr, signed) {
    const leftText = signed ? '' : 'Nizam Personel Sistemi';
    const rightText = dateStr ? `Sayfa ${pageNum} / ${totalPages} · ${DOM.esc(dateStr)}` : `Sayfa ${pageNum} / ${totalPages}`;
    return `<div class="rp-footer"><span>${leftText}</span><span>${rightText}</span></div>`;
  }

  function measureRosterPages(rows, { title, style, mergeGroups, compact, closingHtml, includeSignatures }) {
    if (typeof document === 'undefined' || !document.body || typeof document.createElement !== 'function') {
      return null;
    }
    if (!rows.length) return [[]];

    const probe = document.createElement('div');
    probe.className = 'rp-probe';
    probe.style.cssText = 'position:fixed;left:-10000px;top:0;width:195.2mm;visibility:hidden;pointer-events:none;';
    probe.innerHTML = `${PRINT_CSS}
      <div id="rp-a4-ref" style="height:280mm;"></div>
      <div class="rp-page" id="rp-m-wrap">
        <div class="rp-title">${DOM.esc(title)}</div>
        ${buildTableHtml(rows, { style, mergeGroups: false, compact })}
        ${closingHtml}
        ${buildFooterHtml(99, 99, '30.12.2026', includeSignatures)}
      </div>`;
    document.body.appendChild(probe);
    try {
      const a4Px = probe.querySelector('#rp-a4-ref').getBoundingClientRect().height;
      if (!a4Px || a4Px < 200) return null;
      const titleH = probe.querySelector('.rp-title').getBoundingClientRect().height + 7;
      const theadH = probe.querySelector('thead').getBoundingClientRect().height;
      const footerH = probe.querySelector('.rp-footer').getBoundingClientRect().height + 6;
      const closingEl = probe.querySelector('.rp-closing');
      const closingH = closingEl ? (closingEl.getBoundingClientRect().height + 12) : 0;
      const rowHeights = Array.from(probe.querySelectorAll('tbody tr'), (tr) => tr.getBoundingClientRect().height);
      const bodyBudget = a4Px - titleH - theadH - footerH - 2;

      const sumRange = (s, e) => {
        let total = 0;
        for (let k = s; k < e; k++) total += rowHeights[k];
        return total;
      };

      const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
      const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);
      const insideMerge = new Set();
      if (mergeGroups) {
        for (let i = 1; i < rows.length; i++) {
          if (unitBlocks[i].first < i || (ROS.isSpecialDuty(rows[i]) && dutyBlocks[i].first < i)) {
            insideMerge.add(i);
          }
        }
      }

      // Keep at least 2 rows with signatures, or 1 row with summary (matching pdf_roster_pagination.dart)
      let closingRows = (includeSignatures && rows.length > 1) ? 2 : (closingH > 0 ? 1 : 0);
      while (closingRows > 0 && sumRange(rows.length - closingRows, rows.length) + closingH > bodyBudget) {
        closingRows--;
      }

      const pages = [];
      let start = 0;
      while (start < rows.length) {
        const rem = rows.length - start;
        if (sumRange(start, rows.length) + closingH <= bodyBudget) {
          pages.push(rows.slice(start));
          return pages;
        }
        const stop = Math.max(start + 1, rows.length - closingRows);
        let end = start;
        let acc = 0;
        while (end < stop && acc + rowHeights[end] <= bodyBudget) {
          acc += rowHeights[end];
          end++;
        }
        if (end === start) end = Math.min(stop, start + 1);

        // Pull back slightly to avoid splitting merged blocks
        if (mergeGroups && end < stop) {
          for (let cand = end; cand >= Math.max(start + 8, end - 5); cand--) {
            if (!insideMerge.has(cand)) { end = cand; break; }
          }
        }

        // Rebalance tail when fewer than MIN_TAIL_ROWS would remain on the final page
        if (closingRows > 0 && rows.length - end < MIN_TAIL_ROWS) {
          let balanced = false;
          for (let split = start + Math.floor(rem / 2); split < end; split++) {
            if (mergeGroups && insideMerge.has(split)) continue;
            if (sumRange(start, split) <= bodyBudget && sumRange(split, rows.length) + closingH <= bodyBudget) {
              pages.push(rows.slice(start, split));
              pages.push(rows.slice(split));
              return pages;
            }
          }
          if (!balanced && start + Math.floor(rem / 2) > start) {
            const split = start + Math.floor(rem / 2);
            if (sumRange(start, split) <= bodyBudget && sumRange(split, rows.length) + closingH <= bodyBudget) {
              pages.push(rows.slice(start, split));
              pages.push(rows.slice(split));
              return pages;
            }
          }
        }

        pages.push(rows.slice(start, end));
        start = end;
      }
      if (!pages.length) pages.push([]);
      return pages;
    } finally {
      probe.remove();
    }
  }

  function buildRosterPagesHtml(opts, isLastItem = true) {
    const prefs = ROS.getPrintPrefs();
    const {
      title, rows = [], signers, dateIso = '',
      style = prefs.style,
      includeSignatures = false,
      includeSummaryInPrint = prefs.includeSummaryInPrint,
      fitSinglePage = prefs.fitSinglePage,
    } = opts;

    const mergeGroups = !includeSignatures && style === 'verticalBlock';
    const closingHtml = buildClosingHtml({ rows, signers, includeSignatures, includeSummaryInPrint });
    const closingRes = includeSignatures ? 8 : (includeSummaryInPrint ? 9 : 0);
    const compact = fitSinglePage ? (rows.length > 52 - closingRes) : (rows.length > 60 - closingRes);
    const dateStr = dateIso ? DOM.fmtDateTr(dateIso) : '';

    const measured = measureRosterPages(rows, { title, style, mergeGroups, compact, closingHtml, includeSignatures });
    const pages = measured || ROS.paginateRows(rows, { includeSignatures, includeSummaryInPrint, fitSinglePage, forExcel: false }).pages;
    const totalPages = pages.length;

    return pages.map((pageRows, pIdx) => {
      const isLastOfDoc = pIdx === totalPages - 1;
      const isVeryLast = isLastItem && isLastOfDoc;
      return `<div class="rp-page${isVeryLast ? '' : ' rp-break'}">
        <div class="rp-page-body">
          <div class="rp-title">${DOM.esc(title)}</div>
          ${buildTableHtml(pageRows, { style, mergeGroups, compact })}
          ${isLastOfDoc ? closingHtml : ''}
        </div>
        ${buildFooterHtml(pIdx + 1, totalPages, dateStr, includeSignatures)}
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

  let printSeq = 0;
  function printHtml(html, landscape = false) {
    let host = document.getElementById('print-host');
    if (!host) {
      host = document.createElement('div');
      host.id = 'print-host';
      document.body.appendChild(host);
    }
    host.innerHTML = '';
    const seq = ++printSeq;
    const pageRule = landscape
      ? '<style>@page{size:A4 landscape;margin:7.8mm;}</style>'
      : '<style>@page{size:A4 portrait;margin:8.5mm 7.4mm;}</style>';
    host.innerHTML = pageRule + html;
    const cleanup = () => {
      if (printSeq === seq && host) host.innerHTML = '';
    };
    window.addEventListener('afterprint', cleanup, { once: true });
    window.print();
  }

  function printOfficialRoster(opts) { printHtml(buildPrintHtml(opts), false); }
  function printBatchRosters(items) {
    const html = buildBatchPrintHtml(items);
    if (html) printHtml(html, false);
  }

  Object.assign(ROS, {
    buildPrintHtml, buildBatchPrintHtml, printHtml, printOfficialRoster, printBatchRosters,
  });
})();
