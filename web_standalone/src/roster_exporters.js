// Nizam Standalone v2 — Excel SpreadsheetML Exporters (Print_Area, Print_Titles, PageBreaks)
(() => {
  const ROS = window.NizamRoster;
  const DOM = window.NizamDomain;

  function xmlEsc(s) {
    return String(s ?? '')
      .replace(/[\x00-\x08\x0B\x0C\x0E-\x1F]/g, '')
      .replace(/\r\n?/g, '\n')
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')
      .replace(/\n/g, '&#10;');
  }

  function excelSafe(v) {
    if (DOM && typeof DOM.excelSafeCell === 'function') return DOM.excelSafeCell(v);
    const s = String(v ?? '');
    return /^[=+\-@\t\r]/.test(s) ? `'${s}` : s;
  }

  function cellEsc(v) {
    return xmlEsc(excelSafe(v));
  }

  function safeFilename(name, fallback = 'Nizam_Cikti') {
    if (DOM && typeof DOM.sanitizeFilename === 'function') return DOM.sanitizeFilename(name, fallback);
    const clean = String(name || '').replace(/[\\/:*?"<>|\x00-\x1F]+/g, '_').replace(/^\.+/, '').trim();
    return clean || fallback;
  }

  function downloadBlob(content, filename, mime) {
    const blob = content instanceof Blob ? content : new Blob([content], { type: mime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = safeFilename(filename, 'Nizam_Cikti');
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1500);
  }

  function buildRosterWorksheetXml(sheetName, opts) {
    const { title, rows, signers, includeSignatures = true, fitSinglePage = true } = opts;
    const safeName = String(sheetName || 'Liste').replace(/[\\/*?:[\]]/g, '_').replace(/^'+|'+$/g, '').trim().slice(0, 31).replace(/^'+|'+$/g, '').trim() || 'Liste';
    const escName = xmlEsc(safeName.replace(/'/g, "''"));
    const mergeCells = !includeSignatures;
    const sum = ROS.computeRankSummary(rows);

    const { pages, compact, breaks } = ROS.paginateRows(rows, {
      includeSignatures,
      includeSummaryInPrint: false,
      fitSinglePage,
      forExcel: true,
    });
    const breakSet = new Set(breaks);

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

    let rXml = `<Row ss:Height="30"><Cell ss:MergeAcross="4" ss:StyleID="title"><Data ss:Type="String">${cellEsc(title)}</Data></Cell></Row>`;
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
        c2 = `<Cell ss:Index="2"${md} ss:StyleID="cellCB"><Data ss:Type="String">${cellEsc(r.birligi)}</Data></Cell>`;
      }
      let c5 = '';
      if (!dSpan || i === dBlk.first) {
        const md = dSpan ? ` ss:MergeDown="${dBlk.last - dBlk.first}"` : '';
        const sid = ROS.isSpecialDuty(r) ? 'cellCB' : 'cell';
        c5 = `<Cell ss:Index="5"${md} ss:StyleID="${sid}"><Data ss:Type="String">${cellEsc(r.diger || '')}</Data></Cell>`;
      }
      rXml += `<Row ss:Height="${rowH}">
        <Cell ss:Index="1" ss:StyleID="cellC"><Data ss:Type="Number">${r.sNu}</Data></Cell>
        ${c2}
        <Cell ss:Index="3" ss:StyleID="cellC"><Data ss:Type="String">${cellEsc(r.rutbe)}</Data></Cell>
        <Cell ss:Index="4" ss:StyleID="cellB"><Data ss:Type="String">${cellEsc(r.adSoyad)}</Data></Cell>
        ${c5}
      </Row>`;
      rowCount++;
    }

    if (includeSignatures && signers && signers.length >= 2) {
      rXml += `<Row ss:Height="14"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[0].title)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[1].title)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="24"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[0].name)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[1].name)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[0].rank)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[1].rank)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[0].role)}</Data></Cell><Cell/><Cell ss:MergeAcross="1" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[1].role)}</Data></Cell></Row>`;
      rowCount += 6;
    }

    const lastPrintRow = rowCount;

    rXml += `<Row ss:Height="12"></Row>`;
    rXml += `<Row ss:Height="20"><Cell ss:StyleID="hdr"><Data ss:Type="String">HAZIR KITA</Data></Cell><Cell ss:StyleID="cell"><Data ss:Type="String">${cellEsc(ROS.formatBucketLines(sum.hazirKita).join(' | '))}</Data></Cell><Cell ss:StyleID="hdr"><Data ss:Type="String">GÜLÜŞKÜR</Data></Cell><Cell ss:MergeAcross="1" ss:StyleID="cell"><Data ss:Type="String">${cellEsc(ROS.formatBucketLines(sum.guluskur).join(' | '))}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="20"><Cell ss:StyleID="hdr"><Data ss:Type="String">DİĞER PERSONEL</Data></Cell><Cell ss:MergeAcross="3" ss:StyleID="cell"><Data ss:Type="String">${cellEsc(ROS.formatBucketLines(sum.diger).join(' | '))}</Data></Cell></Row>`;

    const isSinglePage = pages.length <= 1;
    const printXml = isSinglePage
      ? '<FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>1</FitHeight></Print>'
      : '<FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>0</FitHeight></Print>';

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
    if (!Array.isArray(sheets) || !sheets.length) return false;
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
    return true;
  }

  Object.assign(ROS, {
    xmlEsc, cellEsc, safeFilename, downloadBlob, wrapSpreadsheetXml, buildRosterWorksheetXml,
    buildLandscapePrintBlock, exportOfficialExcel, exportMultiSheetRosterExcel,
  });
})();
