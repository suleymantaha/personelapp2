// Nizam Standalone v2 — Official Roster Engine (Exact Flutter PDF/Print Pagination, Vertical Block Merge, Excel MergeDown, PNG, WhatsApp)
window.NizamRoster = (() => {
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  function formatOfficialTitle(dateIso, timeRange) {
    const tr = timeRange && timeRange.trim() ? ` (${timeRange.trim()} SAATLERİ ARASI)` : '';
    return `${I18N.OFFICIAL.unitName} ${DOM.fmtDateTr(dateIso)} TARİHİ${tr} ${I18N.OFFICIAL.defaultActivityName} PERSONEL İSİM LİSTESİ`;
  }

  function buildRosterRows(state, activityIds, { combinedUnit = false, rankOrdered = false } = {}) {
    const sqMap = new Map(state.tables.squads.map((s) => [s.id, s]));
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const seen = new Set();
    const rows = [];

    for (const actId of activityIds) {
      const asgs = state.tables.assignments.filter((a) => a.faaliyetId === actId && a.durum === 'onaylandi');
      const ordered = DOM.orderAssignmentsForExport(asgs, sqMap, pMap);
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

  function downloadBlob(content, filename, mime) {
    const blob = content instanceof Blob ? content : new Blob([content], { type: mime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = filename;
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1500);
  }

  // Exact Flutter pdf_roster_pagination.dart page chunking so merged blocks never split across pages without labels
  function paginateRows(rows, includeSignatures) {
    if (!rows.length) return [[]];
    const maxPerPage = 44;
    const closingReserve = includeSignatures ? 7 : 8;
    const minTail = 5;
    const closingKeep = includeSignatures && rows.length > 1 ? 2 : 1;

    if (rows.length <= maxPerPage - closingReserve) return [rows];

    const pages = [];
    let start = 0;
    while (start < rows.length) {
      const rem = rows.length - start;
      if (rem <= maxPerPage - closingReserve) {
        pages.push(rows.slice(start));
        break;
      }
      const stop = rows.length - closingKeep;
      let end = Math.min(start + maxPerPage, stop);
      // Avoid tiny final page (<5 rows): rebalance last two pages
      if (rows.length - end < minTail && rem <= (maxPerPage * 2 - closingReserve)) {
        const split = start + Math.ceil(rem / 2);
        if (split - start <= maxPerPage && (rows.length - split) <= maxPerPage - closingReserve) {
          pages.push(rows.slice(start, split));
          pages.push(rows.slice(split));
          break;
        }
      }
      pages.push(rows.slice(start, end));
      start = end;
    }
    return pages;
  }

  function buildPageTableHtml(pageRows, { style, mergeGroups }) {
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

    return `<table class="rp-tbl">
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

  function buildPrintHtml({ title, rows, signers, style = 'verticalBlock', includeSignatures = true, dateIso = '' }) {
    // Exact Flutter rule: pdf_roster_pagination.dart:40 -> mergeCells: signers == null
    const mergeGroups = !includeSignatures && style === 'verticalBlock';
    const pages = paginateRows(rows, includeSignatures);
    const totalPages = pages.length;

    let closingHtml = '';
    if (includeSignatures && signers && signers.length >= 2) {
      closingHtml = `<div style="display:flex;justify-content:space-between;margin-top:16px;">
        ${signers.map((s) => `<div style="width:42%;text-align:center;font-size:9pt;line-height:1.3;">
          <div style="font-weight:700;">${DOM.esc(s.title)}</div>
          <div style="height:24px;"></div>
          <div style="font-weight:700;">${DOM.esc(s.name)}</div>
          <div>${DOM.esc(s.rank)}</div>
          <div>${DOM.esc(s.role)}</div>
        </div>`).join('')}
      </div>`;
    } else {
      const sum = computeRankSummary(rows);
      const boxes = [
        { label: 'HAZIR KITA', lines: formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: formatBucketLines(sum.diger) },
      ];
      closingHtml = `<div style="margin-top:10px;">
        <div style="font-size:9pt;font-weight:700;margin-bottom:4px;">Rütbe İcmali</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;">
          ${boxes.map((b) => `<div style="border:0.8px solid #333;font-size:8.5pt;">
            <div style="background:#D9D9D9;font-weight:700;text-align:center;padding:3px 4px;border-bottom:0.8px solid #333;">${b.label}</div>
            <div style="padding:4px 6px;line-height:1.35;">${b.lines.map((l, idx) => `<div style="${idx === b.lines.length - 1 ? 'font-weight:700;margin-top:2px;' : ''}">${l}</div>`).join('')}</div>
          </div>`).join('')}
        </div>
      </div>`;
    }

    const pagesHtml = pages.map((pageRows, pIdx) => {
      const isLast = pIdx === totalPages - 1;
      return `<div class="rp-page" style="${isLast ? '' : 'page-break-after:always;'}">
        <div>
          <div class="rp-title">${DOM.esc(title)}</div>
          ${buildPageTableHtml(pageRows, { style, mergeGroups })}
          ${isLast ? closingHtml : ''}
        </div>
        <div class="rp-foot">
          <span>${includeSignatures ? '' : 'Nizam ile hazırlandı'}</span>
          <span>Sayfa ${pIdx + 1} / ${totalPages}${dateIso ? ' · ' + DOM.fmtDateTr(dateIso) : ''}</span>
        </div>
      </div>`;
    }).join('');

    return `<style>
      .rp-page{font-family:Roboto,Arial,sans-serif;color:#000;min-height:268mm;display:flex;flex-direction:column;justify-content:space-between;}
      .rp-title{background:#E0E0E0;border:0.8px solid #333;padding:5px 8px;text-align:center;font-weight:700;font-size:10.5pt;margin-bottom:5px;}
      .rp-tbl{width:100%;border-collapse:collapse;font-size:8.8pt;border:0.6px solid #333;}
      .rp-tbl th{background:#D9D9D9;font-weight:700;font-size:9pt;border:0.6px solid #333;padding:3px 4px;text-align:center;}
      .rp-tbl td{border:0.6px solid #333;padding:1.5px 4px;vertical-align:middle;line-height:1.25;}
      .rp-foot{display:flex;justify-content:space-between;font-size:8pt;color:#555;padding-top:4px;}
    </style>${pagesHtml}`;
  }

  function printHtml(html, landscape = false) {
    let host = document.getElementById('print-host');
    if (!host) {
      host = document.createElement('div');
      host.id = 'print-host';
      document.body.appendChild(host);
    }
    const pageRule = landscape ? '<style>@page{size:A4 landscape;margin:8mm;}</style>' : '<style>@page{size:A4 portrait;margin:7mm 8mm;}</style>';
    host.innerHTML = pageRule + html;
    window.print();
  }

  function printOfficialRoster(opts) { printHtml(buildPrintHtml(opts), false); }

  function xmlEsc(s) {
    return String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function buildRosterWorksheetXml(sheetName, { title, rows, signers, includeSignatures = true }) {
    const safeName = sheetName.replace(/[\\/*?:[\]]/g, '_').slice(0, 31) || 'Liste';
    const mergeCells = !includeSignatures;
    const unitBlocks = computeBlocks(rows, sameUnit);
    const dutyBlocks = computeBlocks(rows, sameDuty);
    const sum = computeRankSummary(rows);

    let rXml = `<Row ss:Height="30"><Cell ss:MergeAcross="4" ss:StyleID="title"><Data ss:Type="String">${xmlEsc(title)}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="22">${['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${h}</Data></Cell>`).join('')}</Row>`;

    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const uBlk = unitBlocks[i];
      const dBlk = dutyBlocks[i];
      const uSpan = mergeCells && uBlk.last > uBlk.first;
      const dSpan = mergeCells && isSpecialDuty(r) && dBlk.last > dBlk.first;

      let c2 = '';
      if (!uSpan || i === uBlk.first) {
        const md = uSpan ? ` ss:MergeDown="${uBlk.last - uBlk.first}"` : '';
        c2 = `<Cell ss:Index="2"${md} ss:StyleID="cellCB"><Data ss:Type="String">${xmlEsc(r.birligi)}</Data></Cell>`;
      }
      let c5 = '';
      if (!dSpan || i === dBlk.first) {
        const md = dSpan ? ` ss:MergeDown="${dBlk.last - dBlk.first}"` : '';
        const sid = isSpecialDuty(r) ? 'cellCB' : 'cell';
        c5 = `<Cell ss:Index="5"${md} ss:StyleID="${sid}"><Data ss:Type="String">${xmlEsc(r.diger || '')}</Data></Cell>`;
      }
      rXml += `<Row ss:Height="17">
        <Cell ss:Index="1" ss:StyleID="cellC"><Data ss:Type="Number">${r.sNu}</Data></Cell>
        ${c2}
        <Cell ss:Index="3" ss:StyleID="cellC"><Data ss:Type="String">${xmlEsc(r.rutbe)}</Data></Cell>
        <Cell ss:Index="4" ss:StyleID="cellB"><Data ss:Type="String">${xmlEsc(r.adSoyad)}</Data></Cell>
        ${c5}
      </Row>`;
    }

    if (includeSignatures && signers && signers.length >= 2) {
      rXml += `<Row ss:Height="14"></Row>`;
      rXml += `<Row><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[0].title)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[1].title)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="24"></Row>`;
      rXml += `<Row><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[0].name)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[1].name)}</Data></Cell></Row>`;
      rXml += `<Row><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[0].rank)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[1].rank)}</Data></Cell></Row>`;
      rXml += `<Row><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[0].role)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[1].role)}</Data></Cell></Row>`;
    }
    rXml += `<Row ss:Height="12"></Row>`;
    rXml += `<Row><Cell ss:StyleID="hdr"><Data ss:Type="String">HAZIR KITA</Data></Cell><Cell ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(formatBucketLines(sum.hazirKita).join(' | '))}</Data></Cell><Cell ss:StyleID="hdr"><Data ss:Type="String">GÜLÜŞKÜR</Data></Cell><Cell ss:MergeAcross="1" ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(formatBucketLines(sum.guluskur).join(' | '))}</Data></Cell></Row>`;
    rXml += `<Row><Cell ss:StyleID="hdr"><Data ss:Type="String">DİĞER PERSONEL</Data></Cell><Cell ss:MergeAcross="3" ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(formatBucketLines(sum.diger).join(' | '))}</Data></Cell></Row>`;

    return `<Worksheet ss:Name="${xmlEsc(safeName)}"><Names><NamedRange ss:Name="Print_Titles" ss:RefersTo="='${xmlEsc(safeName)}'!R1:R2"/></Names><Table>
      <Column ss:Width="38"/><Column ss:Width="118"/><Column ss:Width="90"/><Column ss:Width="188"/><Column ss:Width="112"/>
      ${rXml}
    </Table><WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel"><PageSetup><Layout x:Orientation="Portrait" x:CenterHorizontal="1"/><PageMargins x:Bottom="0.35" x:Left="0.25" x:Right="0.25" x:Top="0.35"/></PageSetup><FitToPage/><Print><FitWidth>1</FitWidth><FitHeight>0</FitHeight></Print></WorksheetOptions></Worksheet>`;
  }

  function wrapSpreadsheetXml(worksheetsXml) {
    return `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet" xmlns:x="urn:schemas-microsoft-com:office:excel">
<Styles>
  <Style ss:ID="title"><Font ss:FontName="Calibri" ss:Size="13" ss:Bold="1" ss:Color="#1B365D"/><Interior ss:Color="#E8EEF5" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/></Style>
  <Style ss:ID="hdr"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Interior ss:Color="#D9D9D9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cell"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center" ss:WrapText="1"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cellB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Vertical="Center" ss:WrapText="1"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cellC"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cellCB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="sigB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="sig"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
</Styles>${worksheetsXml}</Workbook>`;
  }

  function exportOfficialExcel(opts, filename) {
    downloadBlob(wrapSpreadsheetXml(buildRosterWorksheetXml('Personel Listesi', opts)), filename || 'Nizam_Liste.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportMultiSheetRosterExcel(sheets, filename) {
    downloadBlob(wrapSpreadsheetXml(sheets.map((s) => buildRosterWorksheetXml(s.name, s)).join('')), filename || 'Birlesik_Listeler.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportOfficialPng({ title, rows, signers, includeSignatures = true }, filename) {
    const mergeCells = !includeSignatures;
    const unitBlocks = computeBlocks(rows, sameUnit);
    const dutyBlocks = computeBlocks(rows, sameDuty);
    const W = 1120, pad = 32, rowH = 30, hdrH = 34, titleH = 58;
    const sum = computeRankSummary(rows);
    const H = Math.min(pad * 2 + titleH + hdrH + rows.length * rowH + (includeSignatures ? 130 : 0) + 148, 16000);
    const c = document.createElement('canvas'); c.width = W; c.height = H;
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#FFFFFF'; ctx.fillRect(0, 0, W, H);

    const cols = [64, 210, 165, 395, W - pad * 2 - 64 - 210 - 165 - 395];
    const colX = [pad, pad + 64, pad + 274, pad + 439, pad + 834];
    let y = pad;

    ctx.fillStyle = '#E8EEF5'; ctx.fillRect(pad, y, W - pad * 2, titleH);
    ctx.strokeStyle = '#333'; ctx.lineWidth = 1.2; ctx.strokeRect(pad, y, W - pad * 2, titleH);
    ctx.fillStyle = '#1B365D'; ctx.font = 'bold 17px Roboto, Arial, sans-serif';
    ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    ctx.fillText(title.slice(0, 92), W / 2, y + titleH / 2);
    y += titleH;

    ['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].forEach((h, i) => {
      ctx.fillStyle = '#D9D9D9'; ctx.fillRect(colX[i], y, cols[i], hdrH);
      ctx.strokeRect(colX[i], y, cols[i], hdrH);
      ctx.fillStyle = '#000'; ctx.font = 'bold 13px Roboto, Arial, sans-serif';
      ctx.textAlign = 'center'; ctx.fillText(h, colX[i] + cols[i] / 2, y + hdrH / 2);
    });
    y += hdrH;
    const dataTop = y;

    rows.forEach((r, idx) => {
      const ry = dataTop + idx * rowH;
      if (ry + rowH > H - 20) return;
      ctx.strokeStyle = '#555'; ctx.lineWidth = 0.8;
      // Col 0, 2, 3 always per row
      [0, 2, 3].forEach((ci) => {
        ctx.strokeRect(colX[ci], ry, cols[ci], rowH);
        ctx.fillStyle = '#000';
        ctx.font = ci === 3 ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = ci === 3 ? 'left' : 'center';
        const txt = ci === 0 ? String(r.sNu) : ci === 2 ? r.rutbe : r.adSoyad;
        ctx.fillText(txt.slice(0, 40), ci === 3 ? colX[ci] + 8 : colX[ci] + cols[ci] / 2, ry + rowH / 2);
      });
      // Col 1 (BİRLİĞİ)
      const ub = unitBlocks[idx];
      if (!mergeCells || idx === ub.first) {
        const bh = mergeCells ? (ub.last - ub.first + 1) * rowH : rowH;
        ctx.strokeRect(colX[1], ry, cols[1], bh);
        ctx.fillStyle = '#000'; ctx.font = 'bold 12.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
        ctx.fillText(r.birligi.slice(0, 24), colX[1] + cols[1] / 2, ry + bh / 2);
      }
      // Col 4 (DİĞER)
      const db = dutyBlocks[idx];
      const sp = isSpecialDuty(r);
      if (!mergeCells || !sp || idx === db.first) {
        const bh = (mergeCells && sp) ? (db.last - db.first + 1) * rowH : rowH;
        ctx.strokeRect(colX[4], ry, cols[4], bh);
        ctx.fillStyle = '#000';
        ctx.font = sp ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = sp ? 'center' : 'left';
        ctx.fillText((r.diger || '').slice(0, 24), sp ? colX[4] + cols[4] / 2 : colX[4] + 8, ry + bh / 2);
      }
    });
    y = dataTop + rows.length * rowH;

    if (includeSignatures && signers && signers.length >= 2) {
      y += 22;
      [0, 1].forEach((idx) => {
        const s = signers[idx]; const cx = idx === 0 ? pad + 210 : W - pad - 210;
        ctx.fillStyle = '#000'; ctx.textAlign = 'center';
        ctx.font = 'bold 13px Roboto, Arial, sans-serif'; ctx.fillText(s.title, cx, y);
        ctx.fillText(s.name, cx, y + 48);
        ctx.font = '12.5px Roboto, Arial, sans-serif';
        ctx.fillText(s.rank, cx, y + 66); ctx.fillText(s.role, cx, y + 84);
      });
      y += 108;
    }

    y += 12;
    const boxW = (W - pad * 2 - 20) / 3;
    [
      { label: 'HAZIR KITA', lines: formatBucketLines(sum.hazirKita) },
      { label: 'GÜLÜŞKÜR', lines: formatBucketLines(sum.guluskur) },
      { label: 'Diğer Tüm Personel', lines: formatBucketLines(sum.diger) },
    ].forEach((b, i) => {
      const bx = pad + i * (boxW + 10);
      ctx.strokeStyle = '#555'; ctx.strokeRect(bx, y, boxW, 110);
      ctx.fillStyle = '#EFEFEF'; ctx.fillRect(bx, y, boxW, 24); ctx.strokeRect(bx, y, boxW, 24);
      ctx.fillStyle = '#000'; ctx.font = 'bold 12px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
      ctx.fillText(b.label, bx + boxW / 2, y + 12);
      ctx.font = '11.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'left';
      b.lines.slice(0, 5).forEach((l, li) => ctx.fillText(l, bx + 10, y + 38 + li * 15));
    });

    c.toBlob((blob) => { if (blob) downloadBlob(blob, filename || 'Nizam_Liste.png', 'image/png'); }, 'image/png');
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
    formatOfficialTitle, buildRosterRows, computeRankSummary, formatBucketLines,
    downloadBlob, buildPrintHtml, printHtml, printOfficialRoster,
    exportOfficialExcel, exportMultiSheetRosterExcel, exportOfficialPng,
    generateWhatsAppText, xmlEsc, wrapSpreadsheetXml,
  };
})();
