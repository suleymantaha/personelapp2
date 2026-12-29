// Nizam Standalone v2 — Roster A4 Print Engine (Native thead Flow + DOM-Measured Vertical-Block Pagination)
(() => {
  const ROS = window.NizamRoster;
  const DOM = window.NizamDomain;

  const PRINT_CSS = `<style>
    #print-host .rp-doc,#print-host .rp-page,.rp-probe .rp-doc,.rp-probe .rp-page{font-family:Roboto,Arial,sans-serif;color:#000;box-sizing:border-box;}
    #print-host .rp-break,.rp-probe .rp-break{page-break-after:always;break-after:page;}
    #print-host .rp-title,.rp-probe .rp-title{background:#E0E0E0;border:0.8px solid #333;padding:3.5px 8px;text-align:center;font-weight:700;font-size:9.8pt;margin-bottom:3px;}
    #print-host .rp-tbl,.rp-probe .rp-tbl{width:100%;border-collapse:collapse;font-size:8.4pt;border:0.6px solid #333;}
    #print-host .rp-tbl thead,.rp-probe .rp-tbl thead{display:table-header-group;}
    #print-host .rp-tbl tbody tr,.rp-probe .rp-tbl tbody tr{break-inside:avoid;page-break-inside:avoid;}
    #print-host .rp-tbl th.rp-tcell,.rp-probe .rp-tbl th.rp-tcell{background:#E0E0E0;border:0.8px solid #333;padding:3.5px 8px;text-align:center;font-weight:700;font-size:9.8pt;}
    #print-host .rp-tbl tr.rp-hrow th,.rp-probe .rp-tbl tr.rp-hrow th{background:#D9D9D9;font-weight:700;font-size:8.6pt;border:0.6px solid #333;padding:2px 4px;text-align:center;}
    #print-host .rp-tbl td,.rp-probe .rp-tbl td{border:0.6px solid #333;padding:1.2px 4px;vertical-align:middle;line-height:1.18;}
    #print-host .rp-tbl.rp-compact,.rp-probe .rp-tbl.rp-compact{font-size:7.8pt;}
    #print-host .rp-tbl.rp-compact tr.rp-hrow th,.rp-probe .rp-tbl.rp-compact tr.rp-hrow th{font-size:8pt;padding:1.5px 3.5px;}
    #print-host .rp-tbl.rp-compact td,.rp-probe .rp-tbl.rp-compact td{padding:0.8px 3.5px;line-height:1.12;}
    #print-host .rp-closing,.rp-probe .rp-closing{break-inside:avoid;page-break-inside:avoid;break-before:avoid;page-break-before:avoid;}
  </style>`;

  function buildTableHtml(rows, { title, style, mergeGroups, compact, titleInThead = false }) {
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
      const dAlign = (!ROS.isSpecialDuty(r) && (r.diger || '').trim()) ? 'text-align:left;' : 'text-align:center;';
      const dBold = ROS.isSpecialDuty(r) ? 'font-weight:700;' : '';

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
      const sum = ROS.computeRankSummary(rows);
      const boxes = [
        { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger) },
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

  function measureVerticalBlockPages(rows, { title, style, compact, closingHtml }) {
    if (typeof document === 'undefined' || !document.body || typeof document.createElement !== 'function') {
      return null;
    }
    const probe = document.createElement('div');
    probe.className = 'rp-probe';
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

      const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
      const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);
      const insideMerge = new Set();
      for (let i = 1; i < rows.length; i++) {
        if (unitBlocks[i].first < i || (ROS.isSpecialDuty(rows[i]) && dutyBlocks[i].first < i)) insideMerge.add(i);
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
        if (end === rows.length) {
          if (sum + closingH <= bodyBudget || rows.length - start <= 2) {
            pages.push(rows.slice(start, end));
            break;
          }
          let pull = end - 1;
          while (pull > start + 1 && rowHeights.slice(pull).reduce((a, b) => a + b, 0) + closingH <= bodyBudget) {
            if (end - pull >= 3) break;
            pull--;
          }
          end = Math.max(start + 1, pull);
        } else {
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
    const prefs = ROS.getPrintPrefs();
    const {
      title, rows, signers,
      style = prefs.style,
      includeSignatures = false,
      includeSummaryInPrint = prefs.includeSummaryInPrint,
      fitSinglePage = prefs.fitSinglePage,
    } = opts;

    const mergeGroups = !includeSignatures && style === 'verticalBlock';
    const closingHtml = buildClosingHtml({ rows, signers, includeSignatures, includeSummaryInPrint });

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

    const compact = fitSinglePage ? rows.length > 56 : rows.length > 62;
    const measuredPages = measureVerticalBlockPages(rows, { title, style, compact, closingHtml });
    const pages = measuredPages || ROS.paginateRows(rows, { includeSignatures, includeSummaryInPrint, fitSinglePage, forExcel: false }).pages;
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
      ? '<style>@page{size:A4 landscape;margin:5mm 6mm;}</style>'
      : '<style>@page{size:A4 portrait;margin:5mm 6mm;}</style>';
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
