// Nizam Standalone v2 — Excel SpreadsheetML (with Print_Area excluding summary rows, Print_Titles, PageBreaks) & Canvas PNG Exporters
(() => {
  const ROS = window.NizamRoster;

  function xmlEsc(s) {
    return String(s ?? '')
      .replace(/[\x00-\x08\x0B\x0C\x0E-\x1F]/g, '')
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function downloadBlob(content, filename, mime) {
    const blob = content instanceof Blob ? content : new Blob([content], { type: mime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = filename;
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1500);
  }

  // Exact Flutter excel_xlsx_military_generator + excel_xlsx_support rules:
  // 1) Print_Area covers ONLY rows 1..lastPrintRow (table + optional signatures) — trailing 3-box summary is NEVER printed!
  // 2) Print_Titles repeats R1:R2 on every printed page.
  // 3) Single-page rosters fit 1x1 automatically; multi-page rosters use FitWidth=1 + explicit RowBreaks without splitting merged labels.
  function buildRosterWorksheetXml(sheetName, opts) {
    const { title, rows, signers, includeSignatures = true, fitSinglePage = true } = opts;
    const safeName = String(sheetName || 'Liste').replace(/[\\/*?:[\]]/g, '_').replace(/^'+|'+$/g, '').trim().slice(0, 31).replace(/^'+|'+$/g, '').trim() || 'Liste';
    const escName = xmlEsc(safeName.replace(/'/g, "''"));
    const mergeCells = !includeSignatures;
    const sum = ROS.computeRankSummary(rows);

    const { pages, compact, breaks } = ROS.paginateRows(rows, {
      includeSignatures,
      includeSummaryInPrint: false, // Excel NEVER prints summary rows
      fitSinglePage,
      forExcel: true,
    });
    const breakSet = new Set(breaks);

    // Split vertical merge blocks at page breaks so every printed page repeats the unit/duty label cleanly
    const sameUnitNoBreak = (a, b, idxNext) => !breakSet.has(idxNext) && ROS.sameUnit(a, b);
    const sameDutyNoBreak = (a, b, idxNext) => !breakSet.has(idxNext) && ROS.sameDuty(a, b);

    const computeSplitBlocks = (pred) => {
      const blocks = new Array(rows.length);
      for (let first = 0; first < rows.length;) {
        let last = first;
        while (last + 1 < rows.length && pred(rows[first], rows[last + 1], last + 1)) last++;
        const b = { first, last };
        for (let i = first; i <= last; i++) blocks[i] = b;
        first = last + 1;
      }
      return blocks;
    };

    const unitBlocks = computeSplitBlocks(sameUnitNoBreak);
    const dutyBlocks = computeSplitBlocks(sameDutyNoBreak);
    const rowH = compact ? 15.5 : 17.5;

    let rXml = `<Row ss:Height="30"><Cell ss:MergeAcross="4" ss:StyleID="title"><Data ss:Type="String">${xmlEsc(title)}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="22">${['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${h}</Data></Cell>`).join('')}</Row>`;
    let rowCount = 2;

    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const uBlk = unitBlocks[i];
      const dBlk = dutyBlocks[i];
      const uSpan = mergeCells && uBlk.last > uBlk.first;
      const dSpan = mergeCells && ROS.isSpecialDuty(r) && dBlk.last > dBlk.first;

      let c2 = '';
      if (!uSpan || i === uBlk.first) {
        const md = uSpan ? ` ss:MergeDown="${uBlk.last - uBlk.first}"` : '';
        c2 = `<Cell ss:Index="2"${md} ss:StyleID="cellCB"><Data ss:Type="String">${xmlEsc(r.birligi)}</Data></Cell>`;
      }
      let c5 = '';
      if (!dSpan || i === dBlk.first) {
        const md = dSpan ? ` ss:MergeDown="${dBlk.last - dBlk.first}"` : '';
        const sid = ROS.isSpecialDuty(r) ? 'cellCB' : 'cell';
        c5 = `<Cell ss:Index="5"${md} ss:StyleID="${sid}"><Data ss:Type="String">${xmlEsc(r.diger || '')}</Data></Cell>`;
      }
      rXml += `<Row ss:Height="${rowH}">
        <Cell ss:Index="1" ss:StyleID="cellC"><Data ss:Type="Number">${r.sNu}</Data></Cell>
        ${c2}
        <Cell ss:Index="3" ss:StyleID="cellC"><Data ss:Type="String">${xmlEsc(r.rutbe)}</Data></Cell>
        <Cell ss:Index="4" ss:StyleID="cellB"><Data ss:Type="String">${xmlEsc(r.adSoyad)}</Data></Cell>
        ${c5}
      </Row>`;
      rowCount++;
    }

    if (includeSignatures && signers && signers.length >= 2) {
      rXml += `<Row ss:Height="14"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[0].title)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[1].title)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="24"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[0].name)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${xmlEsc(signers[1].name)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[0].rank)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[1].rank)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[0].role)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${xmlEsc(signers[1].role)}</Data></Cell></Row>`;
      rowCount += 6;
    }

    // Print_Area ends right here — BEFORE the on-screen 3-box summary info rows!
    const lastPrintRow = rowCount;

    // On-screen reference summary rows (strictly outside Print_Area)
    rXml += `<Row ss:Height="12"></Row>`;
    rXml += `<Row ss:Height="20"><Cell ss:StyleID="hdr"><Data ss:Type="String">HAZIR KITA</Data></Cell><Cell ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(ROS.formatBucketLines(sum.hazirKita).join(' | '))}</Data></Cell><Cell ss:StyleID="hdr"><Data ss:Type="String">GÜLÜŞKÜR</Data></Cell><Cell ss:MergeAcross="1" ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(ROS.formatBucketLines(sum.guluskur).join(' | '))}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="20"><Cell ss:StyleID="hdr"><Data ss:Type="String">DİĞER PERSONEL</Data></Cell><Cell ss:MergeAcross="3" ss:StyleID="cell"><Data ss:Type="String">${xmlEsc(ROS.formatBucketLines(sum.diger).join(' | '))}</Data></Cell></Row>`;

    const isSinglePage = pages.length <= 1;
    const printXml = isSinglePage
      ? '<FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>1</FitHeight></Print>'
      : '<FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>0</FitHeight></Print>';

    // Excel RowBreak uses 0-based row index of the first row on the next page (2 header rows + data index)
    const breaksXml = breaks.length
      ? `<PageBreaks xmlns="urn:schemas-microsoft-com:office:excel"><RowBreaks>${breaks.map((b) => `<RowBreak><Row>${b + 2}</Row></RowBreak>`).join('')}</RowBreaks></PageBreaks>`
      : '';

    return `<Worksheet ss:Name="${xmlEsc(safeName)}"><Names><NamedRange ss:Name="Print_Area" ss:RefersTo="='${escName}'!R1C1:R${lastPrintRow}C5"/><NamedRange ss:Name="Print_Titles" ss:RefersTo="='${escName}'!R1:R2"/></Names><Table>
      <Column ss:Width="38"/><Column ss:Width="118"/><Column ss:Width="90"/><Column ss:Width="188"/><Column ss:Width="112"/>
      ${rXml}
    </Table><WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel"><DoNotDisplayGridlines/><PageSetup><Layout x:Orientation="Portrait" x:CenterHorizontal="1"/><PageMargins x:Bottom="0.35" x:Left="0.25" x:Right="0.25" x:Top="0.35"/></PageSetup>${printXml}</WorksheetOptions>${breaksXml}</Worksheet>`;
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

  function buildLandscapePrintBlock(sheetName, lastRow, lastCol, repeatRows = 'R1:R1') {
    const esc = xmlEsc(String(sheetName).replace(/'/g, "''"));
    return {
      names: `<Names><NamedRange ss:Name="Print_Area" ss:RefersTo="='${esc}'!R1C1:R${lastRow}C${lastCol}"/><NamedRange ss:Name="Print_Titles" ss:RefersTo="='${esc}'!${repeatRows}"/></Names>`,
      options: `<WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel"><DoNotDisplayGridlines/><PageSetup><Layout x:Orientation="Landscape" x:CenterHorizontal="1"/><PageMargins x:Bottom="0.3" x:Left="0.25" x:Right="0.25" x:Top="0.3"/></PageSetup><FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>0</FitHeight></Print></WorksheetOptions>`,
    };
  }

  function exportOfficialExcel(opts, filename) {
    downloadBlob(wrapSpreadsheetXml(buildRosterWorksheetXml('Personel Listesi', opts)), filename || 'Nizam_Liste.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportMultiSheetRosterExcel(sheets, filename) {
    const used = new Set();
    const xml = sheets.map((s, idx) => {
      let base = String(s.name || `Liste_${idx + 1}`).replace(/[\\/*?:[\]]/g, '_').replace(/^'+|'+$/g, '').trim() || `Liste_${idx + 1}`;
      if (base.length > 31) base = base.slice(0, 31).replace(/^'+|'+$/g, '').trim() || `Liste_${idx + 1}`;
      let safe = base, n = 2;
      while (used.has(safe.toUpperCase())) {
        const tag = `_${n++}`;
        safe = `${base.slice(0, 31 - tag.length).trim()}${tag}`;
      }
      used.add(safe.toUpperCase());
      return buildRosterWorksheetXml(safe, s);
    }).join('');
    downloadBlob(wrapSpreadsheetXml(xml), filename || 'Birlesik_Listeler.xls', 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportOfficialPng(opts, filename) {
    const prefs = ROS.getPrintPrefs();
    const { title, rows, signers, includeSignatures = true, includeSummaryInPrint = prefs.includeSummaryInPrint } = opts;
    const mergeCells = !includeSignatures;
    const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
    const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);
    const W = 1120, pad = 32, rowH = 30, hdrH = 34, titleH = 58;
    const sum = ROS.computeRankSummary(rows);
    const showSum = !includeSignatures && includeSummaryInPrint;
    const H = Math.min(pad * 2 + titleH + hdrH + rows.length * rowH + (includeSignatures ? 130 : 0) + (showSum ? 132 : 12), 16000);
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
      [0, 2, 3].forEach((ci) => {
        ctx.strokeRect(colX[ci], ry, cols[ci], rowH);
        ctx.fillStyle = '#000';
        ctx.font = ci === 3 ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = ci === 3 ? 'left' : 'center';
        const txt = ci === 0 ? String(r.sNu) : ci === 2 ? r.rutbe : r.adSoyad;
        ctx.fillText(txt.slice(0, 40), ci === 3 ? colX[ci] + 8 : colX[ci] + cols[ci] / 2, ry + rowH / 2);
      });
      const ub = unitBlocks[idx];
      if (!mergeCells || idx === ub.first) {
        const bh = mergeCells ? (ub.last - ub.first + 1) * rowH : rowH;
        ctx.strokeRect(colX[1], ry, cols[1], bh);
        ctx.fillStyle = '#000'; ctx.font = 'bold 12.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
        ctx.fillText(r.birligi.slice(0, 24), colX[1] + cols[1] / 2, ry + bh / 2);
      }
      const db = dutyBlocks[idx];
      const sp = ROS.isSpecialDuty(r);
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
    } else if (showSum) {
      y += 12;
      const boxW = (W - pad * 2 - 20) / 3;
      [
        { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita) },
        { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur) },
        { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger) },
      ].forEach((b, i) => {
        const bx = pad + i * (boxW + 10);
        ctx.strokeStyle = '#555'; ctx.strokeRect(bx, y, boxW, 110);
        ctx.fillStyle = '#EFEFEF'; ctx.fillRect(bx, y, boxW, 24); ctx.strokeRect(bx, y, boxW, 24);
        ctx.fillStyle = '#000'; ctx.font = 'bold 12px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
        ctx.fillText(b.label, bx + boxW / 2, y + 12);
        ctx.font = '11.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'left';
        b.lines.slice(0, 5).forEach((l, li) => ctx.fillText(l, bx + 10, y + 38 + li * 15));
      });
    }

    c.toBlob((blob) => { if (blob) downloadBlob(blob, filename || 'Nizam_Liste.png', 'image/png'); }, 'image/png');
  }

  Object.assign(ROS, {
    xmlEsc, downloadBlob, wrapSpreadsheetXml, buildRosterWorksheetXml,
    buildLandscapePrintBlock, exportOfficialExcel, exportMultiSheetRosterExcel, exportOfficialPng,
  });
})();
