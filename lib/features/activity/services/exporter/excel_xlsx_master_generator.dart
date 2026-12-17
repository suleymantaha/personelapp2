part of 'excel_xlsx_generator.dart';

List<int> _generateMasterDailyExcelBytes({
  required String title,
  required List<MasterActivityData> activities,
}) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final excel = Excel.createExcel();
  final sheetName = l10n.rosterExportMasterSheetName;
  final sheet = excel[sheetName];
  excel.setDefaultSheet(sheetName);
  if (excel.tables.containsKey('Sheet1')) {
    excel.delete('Sheet1');
  }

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

  final sectionHeaderStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: 12,
    fontColorHex: ExcelColor.fromHexString(DocumentPalette.sectionTextHex),
    backgroundColorHex:
        ExcelColor.fromHexString(DocumentPalette.sectionBackgroundHex),
    horizontalAlign: HorizontalAlign.Left,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _tableBorder,
    rightBorder: _tableBorder,
    topBorder: _tableBorder,
    bottomBorder: _tableBorder,
  );

  final headerStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
    fontSize: 11,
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
    fontSize: 11,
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
    fontSize: 11,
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
    fontSize: 11,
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
    fontSize: 11,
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

  // Row 0: Main Title
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value =
      TextCellValue(title);
  _mergeAndSetOuterBorders(
    sheet,
    startCol: 0,
    startRow: 0,
    endCol: 4,
    endRow: 0,
    baseStyle: titleStyle,
    outerBorder: _noneBorder,
  );
  final titleHeight = _rosterTitleRowHeight(title);
  sheet.setRowHeight(0, titleHeight);

  // Row 1: Common Column Headers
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

  final allRows = activities.expand((activity) => activity.rows).toList();
  const sectionHeight = 28.0;
  final compactRows = _needsCompactRosterRows(
    allRows,
    titleHeight,
    sectionHeight: sectionHeight * activities.length,
  );
  final keepWithSectionHeader = <int>{};
  var currentRow = 2;

  for (final act in activities) {
    // Activity Section Header
    sheet
        .cell(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
        )
        .value = TextCellValue(act.sectionHeader);

    _mergeAndSetOuterBorders(
      sheet,
      startCol: 0,
      startRow: currentRow,
      endCol: 4,
      endRow: currentRow,
      baseStyle: sectionHeaderStyle,
    );
    sheet.setRowHeight(currentRow, sectionHeight);
    currentRow++;
    if (act.rows.isNotEmpty) keepWithSectionHeader.add(currentRow);

    final sectionDataStartRow = currentRow;
    var rowIndex = 0;
    while (rowIndex < act.rows.length) {
      final startRowIndex = currentRow;
      final currentBirlik = act.rows[rowIndex].birligi;
      final currentGroup = act.rows[rowIndex].groupCode;
      var groupLength = 1;
      while (rowIndex + groupLength < act.rows.length &&
          _sameBirlik(
            act.rows[rowIndex + groupLength].birligi,
            currentBirlik,
          ) &&
          act.rows[rowIndex + groupLength].groupCode == currentGroup) {
        groupLength++;
      }
      final isSpecialGroup =
          currentGroup == 'HAZIR_KITA' || currentGroup == 'GULUSKUR';
      final isSpecialStart = isSpecialGroup &&
          (rowIndex == 0 || act.rows[rowIndex - 1].groupCode != currentGroup);

      for (var offset = 0; offset < groupLength; offset++) {
        final r = act.rows[rowIndex + offset];
        sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
        )
          ..value = IntCellValue(r.sNu)
          ..cellStyle = cellCenterStyle;
        sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow),
        )
          ..value = offset == 0 ? TextCellValue(r.birligi) : null
          ..cellStyle = cellCenterBoldStyle;
        sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: currentRow),
        )
          ..value = TextCellValue(r.rutbe)
          ..cellStyle = cellCenterStyle;
        sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow),
        )
          ..value = TextCellValue(r.adSoyad)
          ..cellStyle = cellLeftStyle;
        sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow),
        )
          ..value = !isSpecialGroup || (isSpecialStart && offset == 0)
              ? TextCellValue(r.diger)
              : null
          ..cellStyle = isSpecialGroup ? cellCenterBoldStyle : cellLeftStyle;
        final mergedDiger = isSpecialGroup &&
            ((rowIndex + offset > 0 &&
                    act.rows[rowIndex + offset - 1].groupCode ==
                        currentGroup) ||
                (rowIndex + offset + 1 < act.rows.length &&
                    act.rows[rowIndex + offset + 1].groupCode ==
                        currentGroup));
        sheet.setRowHeight(
          currentRow,
          _rosterRowHeight(
            r,
            compact: compactRows,
            includeBirligi: groupLength <= 1,
            includeDiger: !mergedDiger,
          ),
        );
        currentRow++;
      }

      if (groupLength > 1) {
        _mergeAndSetOuterBorders(
          sheet,
          startCol: 1,
          startRow: startRowIndex,
          endCol: 1,
          endRow: startRowIndex + groupLength - 1,
          baseStyle: cellCenterBoldStyle,
        );
        _ensureMergedGroupHeight(
          sheet,
          startRow: startRowIndex,
          endRow: startRowIndex + groupLength - 1,
          text: currentBirlik,
          width: 114,
        );
      }
      rowIndex += groupLength;
    }

    var spIdx = 0;
    while (spIdx < act.rows.length) {
      final gCode = act.rows[spIdx].groupCode;
      if (gCode == 'HAZIR_KITA' || gCode == 'GULUSKUR') {
        var spEnd = spIdx;
        while (spEnd + 1 < act.rows.length &&
            act.rows[spEnd + 1].groupCode == gCode) {
          spEnd++;
        }
        if (spEnd > spIdx) {
          _mergeAndSetOuterBorders(
            sheet,
            startCol: 4,
            startRow: sectionDataStartRow + spIdx,
            endCol: 4,
            endRow: sectionDataStartRow + spEnd,
            baseStyle: cellCenterBoldStyle,
          );
          _ensureMergedGroupHeight(
            sheet,
            startRow: sectionDataStartRow + spIdx,
            endRow: sectionDataStartRow + spEnd,
            text: act.rows[spIdx].diger,
            width: 126,
          );
        }
        spIdx = spEnd + 1;
      } else {
        spIdx++;
      }
    }
  }

  final lastDataRowNumber = currentRow;
  final print = _planRosterPrint(
    sheet,
    endRow: lastDataRowNumber,
    fixedScale: compactRows,
    keepWithPrevious: keepWithSectionHeader,
  );

  currentRow++;
  final summaryStartRow = currentRow;
  _writeThreeBoxSummary(
    sheet: sheet,
    startRow: currentRow,
    rows: allRows,
    headerStyle: summaryHeaderStyle,
    contentStyle: cellLeftStyle,
  );

  final encoded = _encodeRosterLayout(sheet, summaryStartRow, print.breaks);
  if (encoded == null) {
    throw StateError('Failed to encode master daily Excel workbook');
  }
  return _applyPrintSettings(
    encoded,
    sheetName: sheetName,
    endRow: lastDataRowNumber,
    endColumn: 'G',
    repeatHeaderRange: r'$1:$2',
    printScale: print.scale,
    pageBreakRows: print.breaks,
  );
}
