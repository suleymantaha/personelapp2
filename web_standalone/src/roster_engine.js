// Nizam Standalone v2 — Official Roster Engine (3 A4 Print Styles, Multi-Sheet Excel, Canvas PNG, WhatsApp)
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

  function buildPrintHtml({ title, rows, signers, style = 'verticalBlock', includeSignatures = true }) {
    const mergeBlocks = style === 'verticalBlock' && !includeSignatures;
    let bodyHtml = '';
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const prev = rows[i - 1];
      const next = rows[i + 1];
      const samePrev = prev && prev.groupCode === r.groupCode && prev.birligi === r.birligi;
      const sameNext = next && next.groupCode === r.groupCode && next.birligi === r.birligi;
      const isBandStart = style === 'headerBand' && !samePrev;
      const boldBirlik = style !== 'smartPageChunk' ? 'font-weight:700;' : '';
      const rowBg = isBandStart ? 'background:#E6E6E6;' : '';

      let birlikCell = DOM.esc(r.birligi);
      let birlikBorder = '';
      if (mergeBlocks) {
        let start = i; while (start > 0 && rows[start - 1].groupCode === r.groupCode && rows[start - 1].birligi === r.birligi) start--;
        let end = i; while (end < rows.length - 1 && rows[end + 1].groupCode === r.groupCode && rows[end + 1].birligi === r.birligi) end++;
        const mid = Math.floor((start + end) / 2);
        birlikCell = i === mid ? DOM.esc(r.birligi) : '';
        if (sameNext) birlikBorder += 'border-bottom:none;';
        if (samePrev) birlikBorder += 'border-top:none;';
      }

      bodyHtml += `<tr style="${rowBg}">
        <td style="text-align:center;">${r.sNu}</td>
        <td style="${boldBirlik}${birlikBorder}">${birlikCell}</td>
        <td>${DOM.esc(r.rutbe)}</td>
        <td>${DOM.esc(r.adSoyad)}</td>
        <td>${DOM.esc(r.diger || '')}</td>
      </tr>`;
    }

    let footerHtml = '';
    if (includeSignatures && signers && signers.length >= 2) {
      footerHtml = `<div style="display:flex;justify-content:space-between;margin-top:22px;page-break-inside:avoid;">
        ${signers.map((s) => `<div style="width:42%;text-align:center;font-size:10pt;line-height:1.35;">
          <div style="font-weight:700;">${DOM.esc(s.title)}</div>
          <div style="height:26px;"></div>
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
      footerHtml = `<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-top:14px;page-break-inside:avoid;">
        ${boxes.map((b) => `<div style="border:1px solid #444;padding:6px 8px;font-size:9pt;">
          <div style="font-weight:700;border-bottom:1px solid #999;padding-bottom:3px;margin-bottom:4px;">${b.label}</div>
          ${b.lines.map((l) => `<div>${l}</div>`).join('')}
        </div>`).join('')}
      </div>`;
    }

    return `<div style="font-family:Roboto,Arial,sans-serif;color:#000;font-size:9.5pt;">
      <div style="background:#E8EEF5;border:1px solid #333;padding:8px 10px;text-align:center;font-weight:700;font-size:11pt;margin-bottom:6px;color:#1B365D;">
        ${DOM.esc(title)}
      </div>
      <table style="width:100%;border-collapse:collapse;font-size:9pt;">
        <thead>
          <tr style="background:#D9D9D9;font-weight:700;">
            <th style="width:7%;border:1px solid #444;padding:4px;">S. NU</th>
            <th style="width:20%;border:1px solid #444;padding:4px;">BİRLİĞİ</th>
            <th style="width:15%;border:1px solid #444;padding:4px;">RÜTBE</th>
            <th style="width:37%;border:1px solid #444;padding:4px;">ADI SOYADI</th>
            <th style="width:21%;border:1px solid #444;padding:4px;">DİĞER</th>
          </tr>
        </thead>
        <tbody>${bodyHtml}</tbody>
      </table>
      <style>#print-host td{border:1px solid #555;padding:3px 5px;vertical-align:middle;}</style>
      ${footerHtml}
    </div>`;
  }

  function printHtml(html, landscape = false) {
    let host = document.getElementById('print-host');
    if (!host) {
      host = document.createElement('div');
      host.id = 'print-host';
      document.body.appendChild(host);
    }
    const pageRule = landscape ? '<style>@page{size:A4 landscape;margin:8mm;}</style>' : '<style>@page{size:A4 portrait;margin:8mm;}</style>';
    host.innerHTML = pageRule + html;
    window.print();
  }

  function printOfficialRoster(opts) {
    printHtml(buildPrintHtml(opts), false);
  }

  function xmlEsc(s) {
    return String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function buildRosterWorksheetXml(sheetName, { title, rows, signers, includeSignatures = true }) {
    const safeName = sheetName.replace(/[\\/*?:[\]]/g, '_').slice(0, 31) || 'Liste';
    const sum = computeRankSummary(rows);
    let rXml = `<Row ss:Height="28"><Cell ss:MergeAcross="4" ss:StyleID="title"><Data ss:Type="String">${xmlEsc(title)}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="20">${['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${h}</Data></Cell>`).join('')}</Row>`;
    for (const r of rows) {
      rXml += `<Row ss:Height="17">
        <Cell ss:StyleID="cellC"><Data ss:Type="Number">${r.sNu}</Data></Cell>
        <Cell ss:StyleID="cellB"><Data ss:Type="String">${xmlEsc(r.birligi)}</Data></Cell>
        <Cell ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(r.rutbe)}</Data></Cell>
        <Cell ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(r.adSoyad)}</Data></Cell>
        <Cell ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(r.diger || '')}</Data></Cell>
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

    return `<Worksheet ss:Name="${xmlEsc(safeName)}"><Table>
      <Column ss:Width="38"/><Column ss:Width="120"/><Column ss:Width="92"/><Column ss:Width="185"/><Column ss:Width="110"/>
      ${rXml}
    </Table></Worksheet>`;
  }

  function wrapSpreadsheetXml(worksheetsXml) {
    return `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
<Styles>
  <Style ss:ID="title"><Font ss:FontName="Calibri" ss:Size="12" ss:Bold="1" ss:Color="#1B365D"/><Interior ss:Color="#E8EEF5" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="hdr"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Interior ss:Color="#D9D9D9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cell"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cellB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="cellC"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="sigB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="sig"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
</Styles>${worksheetsXml}</Workbook>`;
  }

  function exportOfficialExcel(opts, filename) {
    const xml = wrapSpreadsheetXml(buildRosterWorksheetXml('Personel Listesi', opts));
    downloadBlob(xml, filename || 'Nizam_Liste.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportMultiSheetRosterExcel(sheets, filename) {
    const xml = wrapSpreadsheetXml(sheets.map((s) => buildRosterWorksheetXml(s.name, s)).join(''));
    downloadBlob(xml, filename || 'Birlesik_Listeler.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportOfficialPng({ title, rows, signers, includeSignatures = true }, filename) {
    const W = 1120, pad = 32, rowH = 30, hdrH = 34, titleH = 58;
    const sum = computeRankSummary(rows);
    const sigH = includeSignatures ? 130 : 0;
    const sumH = 128;
    const H = pad * 2 + titleH + hdrH + rows.length * rowH + sigH + sumH + 24;
    const c = document.createElement('canvas');
    c.width = W; c.height = Math.min(H, 16000);
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#FFFFFF'; ctx.fillRect(0, 0, W, c.height);

    const cols = [64, 210, 165, 395, W - pad * 2 - 64 - 210 - 165 - 395];
    let y = pad;

    ctx.fillStyle = '#E8EEF5'; ctx.fillRect(pad, y, W - pad * 2, titleH);
    ctx.strokeStyle = '#333'; ctx.lineWidth = 1.2; ctx.strokeRect(pad, y, W - pad * 2, titleH);
    ctx.fillStyle = '#1B365D'; ctx.font = 'bold 17px Roboto, Arial, sans-serif';
    ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    ctx.fillText(title.slice(0, 92), W / 2, y + titleH / 2);
    y += titleH;

    const headers = ['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'];
    let x = pad;
    headers.forEach((h, i) => {
      ctx.fillStyle = '#D9D9D9'; ctx.fillRect(x, y, cols[i], hdrH);
      ctx.strokeRect(x, y, cols[i], hdrH);
      ctx.fillStyle = '#000'; ctx.font = 'bold 13px Roboto, Arial, sans-serif';
      ctx.textAlign = 'center'; ctx.fillText(h, x + cols[i] / 2, y + hdrH / 2);
      x += cols[i];
    });
    y += hdrH;

    rows.forEach((r, idx) => {
      if (y + rowH > c.height - 20) return;
      const vals = [String(r.sNu), r.birligi, r.rutbe, r.adSoyad, r.diger || ''];
      x = pad;
      vals.forEach((v, i) => {
        ctx.fillStyle = idx % 2 ? '#FAFAFA' : '#FFFFFF';
        ctx.fillRect(x, y, cols[i], rowH);
        ctx.strokeStyle = '#666'; ctx.lineWidth = 0.8; ctx.strokeRect(x, y, cols[i], rowH);
        ctx.fillStyle = '#000';
        ctx.font = i === 1 ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = i === 0 ? 'center' : 'left';
        ctx.fillText(v.slice(0, 42), i === 0 ? x + cols[i] / 2 : x + 8, y + rowH / 2);
        x += cols[i];
      });
      y += rowH;
    });

    if (includeSignatures && signers && signers.length >= 2) {
      y += 22;
      [0, 1].forEach((idx) => {
        const s = signers[idx];
        const cx = idx === 0 ? pad + 210 : W - pad - 210;
        ctx.fillStyle = '#000'; ctx.textAlign = 'center';
        ctx.font = 'bold 13px Roboto, Arial, sans-serif'; ctx.fillText(s.title, cx, y);
        ctx.fillText(s.name, cx, y + 48);
        ctx.font = '12.5px Roboto, Arial, sans-serif';
        ctx.fillText(s.rank, cx, y + 66);
        ctx.fillText(s.role, cx, y + 84);
      });
      y += 108;
    }

    y += 12;
    const boxW = (W - pad * 2 - 20) / 3;
    const boxes = [
      { label: 'HAZIR KITA', lines: formatBucketLines(sum.hazirKita) },
      { label: 'GÜLÜŞKÜR', lines: formatBucketLines(sum.guluskur) },
      { label: 'Diğer Tüm Personel', lines: formatBucketLines(sum.diger) },
    ];
    boxes.forEach((b, i) => {
      const bx = pad + i * (boxW + 10);
      ctx.strokeStyle = '#555'; ctx.strokeRect(bx, y, boxW, 110);
      ctx.fillStyle = '#EFEFEF'; ctx.fillRect(bx, y, boxW, 24);
      ctx.strokeRect(bx, y, boxW, 24);
      ctx.fillStyle = '#000'; ctx.font = 'bold 12px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
      ctx.fillText(b.label, bx + boxW / 2, y + 12);
      ctx.font = '11.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'left';
      b.lines.slice(0, 5).forEach((l, li) => ctx.fillText(l, bx + 10, y + 38 + li * 15));
    });

    c.toBlob((blob) => { if (blob) downloadBlob(blob, filename || 'Nizam_Liste.png', 'image/png'); }, 'image/png');
  }

  function generateWhatsAppText({ title, rows }) {
    const padR = (s, n) => String(s || '').padEnd(n, ' ');
    const lines = [
      '==============================================',
      title,
      '==============================================',
      'S.NU | BİRLİĞİ          | RÜTBE        | ADI SOYADI            | DİĞER',
      '----------------------------------------------------------------------',
      ...rows.map((r) => `${padR(r.sNu, 4)} | ${padR(r.birligi, 16)} | ${padR(r.rutbe, 12)} | ${padR(r.adSoyad, 21)} | ${r.diger || ''}`),
      '==============================================',
    ];
    return lines.join('\n');
  }

  return {
    formatOfficialTitle, buildRosterRows, computeRankSummary, formatBucketLines,
    downloadBlob, buildPrintHtml, printHtml, printOfficialRoster,
    exportOfficialExcel, exportMultiSheetRosterExcel, exportOfficialPng,
    generateWhatsAppText, xmlEsc, wrapSpreadsheetXml,
  };
})();
