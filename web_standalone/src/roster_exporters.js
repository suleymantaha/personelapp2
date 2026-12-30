// Nizam Standalone v2 — Excel SpreadsheetML Exporters (7-Col Shared Grid, 3-Box Summary, Mobile Print Parity)
(() => {
  const ROS = window.NizamRoster;
  const DOM = window.NizamDomain;

  // 7-column grid totaling 760px (= 570pt) matching excel_xlsx_layout.dart
  // Edges: [0, 75, 234, 253.33, 365, 506.67, 580, 760] px -> ×0.75 pt
  const GRID_COLS_PT = [56.25, 119.25, 14.5, 83.75, 106.25, 55, 135];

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

  function computeSplitBlocks(rows, pred) {
    const blocks = new Array(rows.length);
    for (let first = 0; first < rows.length;) {
      let last = first;
      while (last + 1 < rows.length && pred(rows[first], rows[last + 1], last + 1)) last++;
      const b = { first, last };
      for (let i = first; i <= last; i++) blocks[i] = b;
      first = last + 1;
    }
    return blocks;
  }

  function buildThreeBoxSummaryXml(sum, hdrStyle, cellStyle) {
    const boxes = [
      { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita), idx: 1, merge: 2 },
      { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur), idx: 4, merge: 1 },
      { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger), idx: 6, merge: 1 },
    ];
    // Split detail lines from trailing "Toplam N" line
    const details = boxes.map((b) => ({
      items: b.lines.slice(0, Math.max(0, b.lines.length - 1)),
      total: b.lines[b.lines.length - 1] || 'Toplam 0',
    }));
    const maxLines = Math.max(0, ...details.map((d) => d.items.length));

    let xml = `<Row ss:Height="20">${boxes.map((b) =>
      `<Cell ss:Index="${b.idx}" ss:MergeAcross="${b.merge}" ss:StyleID="${hdrStyle}"><Data ss:Type="String">${cellEsc(b.label)}</Data></Cell>`
    ).join('')}</Row>`;

    for (let li = 0; li < maxLines; li++) {
      xml += `<Row ss:Height="17">${boxes.map((b, bi) => {
        const val = li < details[bi].items.length ? details[bi].items[li] : '';
        return `<Cell ss:Index="${b.idx}" ss:MergeAcross="${b.merge}" ss:StyleID="${cellStyle}"><Data ss:Type="String">${cellEsc(val)}</Data></Cell>`;
      }).join('')}</Row>`;
    }

    xml += `<Row ss:Height="18">${boxes.map((b, bi) =>
      `<Cell ss:Index="${b.idx}" ss:MergeAcross="${b.merge}" ss:StyleID="${cellStyle}"><Data ss:Type="String">${cellEsc(details[bi].total)}</Data></Cell>`
    ).join('')}</Row>`;

    return xml;
  }

  function buildRosterWorksheetXml(sheetName, opts) {
    const { title, rows, signers, includeSignatures = true, fitSinglePage = true } = opts;
    const safeName = String(sheetName || 'Liste').replace(/[\\/*?:[\]]/g, '_').replace(/^'+|'+$/g, '').trim().slice(0, 31).replace(/^'+|'+$/g, '').trim() || 'Liste';
    const escName = xmlEsc(safeName.replace(/'/g, "''"));
    const mergeCells = !includeSignatures;
    const sum = ROS.computeRankSummary(rows);
    const M = ROS.ROSTER_METRICS;

    const titleH = ROS.estimateTitleRowHeight(title);
    const headerRowH = M.ROSTER_HEADER_HEIGHT;
    const compactRows = includeSignatures || (fitSinglePage && ROS.needsCompactExcelRows(rows, titleH));

    // Pre-compute raw vertical blocks for accurate height calculation
    const rawUnitBlocks = computeSplitBlocks(rows, (a, b) => ROS.sameUnit(a, b));
    const rawDutyBlocks = computeSplitBlocks(rows, (a, b) => ROS.sameDuty(a, b));

    const rowHeights = rows.map((r, i) => {
      const mergedBirligi = mergeCells && rawUnitBlocks[i].last > rawUnitBlocks[i].first;
      const mergedDiger = mergeCells && ROS.isSpecialDuty(r) && rawDutyBlocks[i].last > rawDutyBlocks[i].first;
      return ROS.estimateRosterRowHeight(r, {
        compact: compactRows,
        signed: includeSignatures,
        includeBirligi: !mergedBirligi,
        includeDiger: !mergedDiger,
      });
    });

    if (mergeCells) {
      for (let i = 0; i < rows.length;) {
        const blk = rawUnitBlocks[i];
        if (blk.last > blk.first) {
          ROS.ensureMergedGroupHeights(rowHeights, blk.first, blk.last, rows[i].birligi, M.COL_W_BIRLIGI_PT, includeSignatures);
        }
        i = blk.last + 1;
      }
      for (let i = 0; i < rows.length;) {
        const blk = rawDutyBlocks[i];
        if (ROS.isSpecialDuty(rows[i]) && blk.last > blk.first) {
          ROS.ensureMergedGroupHeights(rowHeights, blk.first, blk.last, rows[i].diger, M.COL_W_DIGER_PT, includeSignatures);
        }
        i = blk.last + 1;
      }
    }

    const insideMerge = new Set();
    if (mergeCells) {
      for (let i = 1; i < rows.length; i++) {
        if (rawUnitBlocks[i].first < i || (ROS.isSpecialDuty(rows[i]) && rawDutyBlocks[i].first < i)) {
          insideMerge.add(i);
        }
      }
    }

    const printedHeaderH = ROS.printedRowHeight(titleH) + ROS.printedRowHeight(headerRowH);
    const plan = ROS.planExcelPrint(rowHeights, printedHeaderH, insideMerge, {
      fixedScale: fitSinglePage && compactRows,
      lastBreakRow: includeSignatures && rows.length > 2 ? rows.length - 2 : null,
    });
    const breakSet = new Set(plan.breaks);

    // Split vertical blocks across page breaks so merged labels repeat on the next page
    const unitBlocks = computeSplitBlocks(rows, (a, b, idxNext) => !breakSet.has(idxNext) && ROS.sameUnit(a, b));
    const dutyBlocks = computeSplitBlocks(rows, (a, b, idxNext) => !breakSet.has(idxNext) && ROS.sameDuty(a, b));

    const cStyle = includeSignatures ? 'sCell' : 'cell';
    const cBStyle = includeSignatures ? 'sCellB' : 'cellB';
    const cCStyle = includeSignatures ? 'sCellC' : 'cellC';
    const cCBStyle = includeSignatures ? 'sCellCB' : 'cellCB';
    const hStyle = includeSignatures ? 'sHdr' : 'hdr';

    let rXml = `<Row ss:Height="${titleH.toFixed(2)}"><Cell ss:MergeAcross="6" ss:StyleID="title"><Data ss:Type="String">${cellEsc(title)}</Data></Cell></Row>`;
    rXml += `<Row ss:Height="${headerRowH}">` +
      `<Cell ss:Index="1" ss:StyleID="${hStyle}"><Data ss:Type="String">S. NU</Data></Cell>` +
      `<Cell ss:Index="2" ss:StyleID="${hStyle}"><Data ss:Type="String">BİRLİĞİ</Data></Cell>` +
      `<Cell ss:Index="3" ss:MergeAcross="1" ss:StyleID="${hStyle}"><Data ss:Type="String">RÜTBE</Data></Cell>` +
      `<Cell ss:Index="5" ss:MergeAcross="1" ss:StyleID="${hStyle}"><Data ss:Type="String">ADI SOYADI</Data></Cell>` +
      `<Cell ss:Index="7" ss:StyleID="${hStyle}"><Data ss:Type="String">DİĞER</Data></Cell></Row>`;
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
        c2 = `<Cell ss:Index="2"${md} ss:StyleID="${cCBStyle}"><Data ss:Type="String">${cellEsc(r.birligi)}</Data></Cell>`;
      }
      let c7 = '';
      if (!dSpan || i === dBlk.first) {
        const md = dSpan ? ` ss:MergeDown="${dBlk.last - dBlk.first}"` : '';
        const sid = ROS.isSpecialDuty(r) ? cCBStyle : cStyle;
        c7 = `<Cell ss:Index="7"${md} ss:StyleID="${sid}"><Data ss:Type="String">${cellEsc(r.diger || '')}</Data></Cell>`;
      }
      rXml += `<Row ss:Height="${rowHeights[i].toFixed(2)}">` +
        `<Cell ss:Index="1" ss:StyleID="${cCStyle}"><Data ss:Type="Number">${r.sNu}</Data></Cell>` +
        c2 +
        `<Cell ss:Index="3" ss:MergeAcross="1" ss:StyleID="${cCStyle}"><Data ss:Type="String">${cellEsc(r.rutbe)}</Data></Cell>` +
        `<Cell ss:Index="5" ss:MergeAcross="1" ss:StyleID="${cBStyle}"><Data ss:Type="String">${cellEsc(r.adSoyad)}</Data></Cell>` +
        c7 + `</Row>`;
      rowCount++;
    }

    if (includeSignatures && signers && signers.length >= 2) {
      rXml += `<Row ss:Height="14"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:Index="1" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[0].title)}</Data></Cell><Cell ss:Index="5" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[1].title)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="24"></Row>`;
      rXml += `<Row ss:Height="18"><Cell ss:Index="1" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[0].name)}</Data></Cell><Cell ss:Index="5" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">${cellEsc(signers[1].name)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:Index="1" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[0].rank)}</Data></Cell><Cell ss:Index="5" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[1].rank)}</Data></Cell></Row>`;
      rXml += `<Row ss:Height="17"><Cell ss:Index="1" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[0].role)}</Data></Cell><Cell ss:Index="5" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${cellEsc(signers[1].role)}</Data></Cell></Row>`;
      rowCount += 6;
    }

    const lastPrintRow = rowCount;
    rXml += `<Row ss:Height="12"></Row>`;
    rXml += buildThreeBoxSummaryXml(sum, hStyle, cStyle);

    const printXml = plan.scale === null
      ? '<FitToPage/><Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><FitWidth>1</FitWidth><FitHeight>1</FitHeight></Print>'
      : `<Print><ValidPrinterInfo/><PaperSizeIndex>9</PaperSizeIndex><Scale>${plan.scale}</Scale></Print>`;

    const breaksXml = plan.breaks.length
      ? `<PageBreaks xmlns="urn:schemas-microsoft-com:office:excel"><RowBreaks>${plan.breaks.map((b) => `<RowBreak><Row>${b + 2}</Row></RowBreak>`).join('')}</RowBreaks></PageBreaks>`
      : '';

    const colXml = GRID_COLS_PT.map((w) => `<Column ss:Width="${w}"/>`).join('');

    return `<Worksheet ss:Name="${xmlEsc(safeName)}"><Names><NamedRange ss:Name="Print_Area" ss:RefersTo="='${escName}'!R1C1:R${lastPrintRow}C7"/><NamedRange ss:Name="Print_Titles" ss:RefersTo="='${escName}'!R1:R2"/></Names><Table>${colXml}${rXml}</Table><WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel"><DoNotDisplayGridlines/><PageSetup><Layout x:Orientation="Portrait" x:CenterHorizontal="1"/><PageMargins x:Bottom="0.35" x:Left="0.25" x:Right="0.25" x:Top="0.35"/></PageSetup>${printXml}</WorksheetOptions>${breaksXml}</Worksheet>`;
  }

  function wrapSpreadsheetXml(worksheetsXml) {
    const bdr = '<Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders>';
    return `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet" xmlns:x="urn:schemas-microsoft-com:office:excel">
<Styles>
  <Style ss:ID="title"><Font ss:FontName="Calibri" ss:Size="14" ss:Bold="1" ss:Color="#1B365D"/><Interior ss:Color="#E8EEF5" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/></Style>
  <Style ss:ID="hdr"><Font ss:FontName="Calibri" ss:Size="11" ss:Bold="1"/><Interior ss:Color="#D9D9D9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="cell"><Font ss:FontName="Calibri" ss:Size="11"/><Alignment ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="cellB"><Font ss:FontName="Calibri" ss:Size="11" ss:Bold="1"/><Alignment ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="cellC"><Font ss:FontName="Calibri" ss:Size="11"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="cellCB"><Font ss:FontName="Calibri" ss:Size="11" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="sHdr"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Interior ss:Color="#D9D9D9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="sCell"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="sCellB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="sCellC"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
  <Style ss:ID="sCellCB"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/>${bdr}</Style>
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
