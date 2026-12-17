part of 'excel_xlsx_generator.dart';

class _BuiltRosterSheet {
  const _BuiltRosterSheet({
    required this.sheet,
    required this.sheetName,
    required this.summaryStartRow,
    required this.lastPrintRowNumber,
    required this.printScale,
    required this.pageBreakRows,
  });

  final Sheet sheet;
  final String sheetName;
  final int summaryStartRow;
  final int lastPrintRowNumber;
  final int? printScale;
  final List<int> pageBreakRows;
}

List<int> _generateMilitaryExcelBytes({
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  bool mergeCells = true,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  String? timeRange,
  required bool paginateForPrint,
}) {
  final built = _buildMilitaryRosterSheet(
    faaliyetAdi: faaliyetAdi,
    tarih: tarih,
    rows: rows,
    mergeCells: mergeCells,
    includeSignatures: includeSignatures,
    signers: signers,
    timeRange: timeRange,
    paginateForPrint: paginateForPrint,
  );
  final encoded = _encodeRosterLayout(
    built.sheet,
    built.summaryStartRow,
    built.pageBreakRows,
  );
  if (encoded == null) throw StateError('Failed to encode military Excel');
  return _applyPrintSettings(
    encoded,
    sheetName: built.sheetName,
    endRow: built.lastPrintRowNumber,
    endColumn: 'G',
    repeatHeaderRange: r'$1:$2',
    printScale: built.printScale,
    pageBreakRows: built.pageBreakRows,
  );
}

_BuiltRosterSheet _buildMilitaryRosterSheet({
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  String? customSheetName,
  bool mergeCells = true,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  String? timeRange,
  required bool paginateForPrint,
}) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final excel = Excel.createExcel();
  final sheetName = customSheetName ?? l10n.rosterExportSheetName;
  final sheet = excel[sheetName];
  excel.setDefaultSheet(sheetName);
  if (excel.tables.containsKey('Sheet1')) {
    excel.delete('Sheet1');
  }

  final titleHeader = OfficialRosterTitle.format(
    faaliyetAdi,
    tarih,
    timeRange: timeRange,
  );

  final titleStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: 14,
    fontColorHex: ExcelColor.fromHexString(DocumentPalette.titleTextHex),
    backgroundColorHex:
        ExcelColor.fromHexString(DocumentPalette.titleBackgroundHex),
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
  );

  final headerStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: includeSignatures ? 10 : 11,
    backgroundColorHex:
        ExcelColor.fromHexString(DocumentPalette.tableHeaderHex),
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  final cellCenterStyle = CellStyle(
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: includeSignatures ? 10 : 11,
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  final cellCenterBoldStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: includeSignatures ? 10 : 11,
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  final cellLeftStyle = CellStyle(
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: includeSignatures ? 10 : 11,
    horizontalAlign: HorizontalAlign.Left,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  final summaryHeaderStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: includeSignatures ? 10 : 11,
    backgroundColorHex:
        ExcelColor.fromHexString(DocumentPalette.tableHeaderHex),
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  // Row 0: Title Header
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value =
      TextCellValue(titleHeader);

  _mergeAndSetOuterBorders(
    sheet,
    startCol: 0,
    startRow: 0,
    endCol: 4,
    endRow: 0,
    baseStyle: titleStyle,
    outerBorder: _noneBorder,
  );
  final titleHeight = _rosterTitleRowHeight(titleHeader);
  sheet.setRowHeight(0, titleHeight);

  // Row 1: Table Headers
  final headers = [
    l10n.rosterHeaderSerialNo,
    l10n.rosterHeaderUnit,
    l10n.rosterHeaderRank,
    l10n.rosterHeaderFullName,
    l10n.rosterHeaderOther,
  ];
  for (var c = 0; c < headers.length; c++) {
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 1))
      ..value = TextCellValue(headers[c])
      ..cellStyle = headerStyle;
  }
  sheet.setRowHeight(1, _rosterHeaderHeight);

  final compactRows = includeSignatures ||
      (paginateForPrint && _needsCompactRosterRows(rows, titleHeight));
  var currentRow = 2;
  final dataStartRow = currentRow;
  var i = 0;
  final n = rows.length;

  while (i < n) {
    final currentBirlik = rows[i].birligi;
    final currentGroup = rows[i].groupCode;

    var mergeCount = 0;
    while (i + mergeCount + 1 < n &&
        _sameBirlik(rows[i + mergeCount + 1].birligi, currentBirlik) &&
        rows[i + mergeCount + 1].groupCode == currentGroup) {
      mergeCount++;
    }
    final isSpecialGroup =
        currentGroup == 'HAZIR_KITA' || currentGroup == 'GULUSKUR';
    final isSpecialStart =
        isSpecialGroup && (i == 0 || rows[i - 1].groupCode != currentGroup);

    final startRowIndex = currentRow;

    for (var j = 0; j <= mergeCount; j++) {
      final r = rows[i + j];
      final rIndex = startRowIndex + j;

      // Col 0: S. NU
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rIndex))
        ..value = IntCellValue(r.sNu)
        ..cellStyle = cellCenterStyle;

      // Col 1: BİRLİĞİ
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rIndex))
        ..value = j == 0 ? TextCellValue(r.birligi) : null
        ..cellStyle = cellCenterBoldStyle;

      // Col 2: RÜTBE
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rIndex))
        ..value = TextCellValue(r.rutbe)
        ..cellStyle = cellCenterStyle;

      // Col 3: ADI SOYADI
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rIndex))
        ..value = TextCellValue(r.adSoyad)
        ..cellStyle = cellLeftStyle;

      // Col 4: DİĞER
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rIndex))
        ..value = !isSpecialGroup || (isSpecialStart && j == 0)
            ? TextCellValue(r.diger)
            : null
        ..cellStyle = isSpecialGroup ? cellCenterBoldStyle : cellLeftStyle;
      final mergedBirligi = mergeCells && mergeCount > 0;
      final mergedDiger = mergeCells &&
          isSpecialGroup &&
          ((i + j > 0 && rows[i + j - 1].groupCode == currentGroup) ||
              (i + j + 1 < n && rows[i + j + 1].groupCode == currentGroup));
      sheet.setRowHeight(
        rIndex,
        !paginateForPrint && !includeSignatures
            ? _excelRowHeightFor(r)
            : _rosterRowHeight(
                r,
                compact: compactRows,
                signed: includeSignatures,
                legacy: !paginateForPrint,
                includeBirligi: !mergedBirligi,
                includeDiger: !mergedDiger,
              ),
      );
    }

    if (mergeCount > 0) {
      _mergeAndSetOuterBorders(
        sheet,
        startCol: 1,
        startRow: startRowIndex,
        endCol: 1,
        endRow: startRowIndex + mergeCount,
        baseStyle: cellCenterBoldStyle,
      );
      if (mergeCells && (paginateForPrint || includeSignatures)) {
        _ensureMergedGroupHeight(
          sheet,
          startRow: startRowIndex,
          endRow: startRowIndex + mergeCount,
          text: currentBirlik,
          width: 114,
          signed: includeSignatures,
          legacy: !paginateForPrint,
        );
      }
    }

    currentRow += mergeCount + 1;
    i += mergeCount + 1;
  }

  var spIdx = 0;
  while (spIdx < n) {
    final gCode = rows[spIdx].groupCode;
    if (gCode == 'HAZIR_KITA' || gCode == 'GULUSKUR') {
      var spEnd = spIdx;
      while (spEnd + 1 < n && rows[spEnd + 1].groupCode == gCode) {
        spEnd++;
      }
      if (spEnd > spIdx) {
        _mergeAndSetOuterBorders(
          sheet,
          startCol: 4,
          startRow: dataStartRow + spIdx,
          endCol: 4,
          endRow: dataStartRow + spEnd,
          baseStyle: cellCenterBoldStyle,
        );
        if (mergeCells && (paginateForPrint || includeSignatures)) {
          _ensureMergedGroupHeight(
            sheet,
            startRow: dataStartRow + spIdx,
            endRow: dataStartRow + spEnd,
            text: rows[spIdx].diger,
            width: 126,
            signed: includeSignatures,
            legacy: !paginateForPrint,
          );
        }
      }
      spIdx = spEnd + 1;
    } else {
      spIdx++;
    }
  }

  var lastPrintRowNumber = currentRow;
  int? signatureStartRow;
  if (includeSignatures) {
    sheet.setRowHeight(currentRow, 14);
    currentRow += 1;
    signatureStartRow = currentRow;
    lastPrintRowNumber = _writeRosterSignatures(
          sheet,
          currentRow,
          signers,
          growRows: paginateForPrint,
        ) +
        1;
    currentRow = lastPrintRowNumber;
  }
  final print = _planRosterPrint(
    sheet,
    endRow: lastPrintRowNumber,
    fixedScale: paginateForPrint && compactRows,
    // Keep the last two personnel rows with the signature block.
    lastBreakRow:
        includeSignatures ? dataStartRow + math.max(0, rows.length - 2) : null,
  );

  currentRow += 1;
  final summaryStartRow = currentRow;
  _writeThreeBoxSummary(
    sheet: sheet,
    startRow: currentRow,
    rows: rows,
    headerStyle: summaryHeaderStyle,
    contentStyle: cellLeftStyle,
  );

  if (!mergeCells) {
    // Disable vertical personnel grouping and restore each row's values/borders.
    // The final layout restores structural horizontal field/summary spans.
    for (final range in sheet.spannedItems.toList()) {
      final startRow = int.parse(RegExp(r'\d+').firstMatch(range)!.group(0)!);
      final isSignature = signatureStartRow != null &&
          startRow >= signatureStartRow + 1 &&
          startRow <= signatureStartRow + 5;
      if (range != 'A1:E1' && !isSignature) {
        sheet.unMerge(range);
      }
    }
    for (var index = 0; index < rows.length; index++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: index + 2))
          .value = TextCellValue(
        rows[index].birligi,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: index + 2))
          .value = TextCellValue(
        rows[index].diger,
      );
      final styles = [
        cellCenterStyle,
        cellCenterBoldStyle,
        cellCenterStyle,
        cellLeftStyle,
        cellLeftStyle,
      ];
      for (var column = 0; column < styles.length; column++) {
        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: column,
                rowIndex: index + 2,
              ),
            )
            .cellStyle = styles[column];
      }
    }
  }

  return _BuiltRosterSheet(
    sheet: sheet,
    sheetName: sheetName,
    summaryStartRow: summaryStartRow,
    lastPrintRowNumber: lastPrintRowNumber,
    printScale: print.scale,
    pageBreakRows: print.breaks,
  );
}
