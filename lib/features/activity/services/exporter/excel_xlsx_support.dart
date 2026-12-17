part of 'excel_xlsx_generator.dart';

List<(String, String)> _summaryGroups(AppLocalizations l10n) => [
      (l10n.activityTemplateHazirKita, 'HAZIR_KITA'),
      (l10n.activityTemplateGuluskur, 'GULUSKUR'),
      (l10n.rosterGroupAllOtherPersonnel, 'DIGER_TUM_PERSONEL'),
    ];

final _tableBorder = Border(
  borderStyle: BorderStyle.Thin,
  borderColorHex: ExcelColor.fromHexString(DocumentPalette.inkHex),
);

final _noneBorder = Border(borderStyle: BorderStyle.None);

/// Calibri 14 pt title on the 760 px wide merged personnel table. Estimate
/// word wrapping before encoding XLSX: Excel needs an explicit row height for
/// merged cells and the image renderer must use that same geometry.
double _rosterTitleRowHeight(String title) {
  const availableWidth = 553.0; // 760 px at 96 dpi, less cell side margins.

  double glyphWidth(String c) {
    if ('ilI.,:;!| '.contains(c)) return 3.7;
    if ('MW@%ĞÖÜ'.contains(c)) return 12.6;
    if (c.toUpperCase() == c && c.toLowerCase() != c) return 9.5;
    return 7.3;
  }

  var lines = 0;
  for (final paragraph in title.split('\n')) {
    lines++;
    var used = 0.0;
    for (final word in paragraph.split(RegExp(r'\s+'))) {
      final width =
          word.split('').fold<double>(0, (sum, c) => sum + glyphWidth(c));
      if (used > 0 && used + 3.7 + width > availableWidth) {
        lines++;
        used = 0;
      }
      if (width > availableWidth) {
        lines += (width / availableWidth).ceil() - 1;
        used = width % availableWidth;
      } else {
        used += (used == 0 ? 0 : 3.7) + width;
      }
    }
  }
  // 18 pt line pitch and 8 pt of clear space above and below the glyphs.
  final height = lines * 18.0 + 16;
  return height < 32 ? 32 : height;
}

double _excelRowHeightFor(MilitaryRosterRow row) {
  final longest = [
    row.adSoyad.length,
    row.diger.length,
    row.rutbe.length,
  ].fold<int>(0, (max, length) => length > max ? length : max);
  return longest > 32 ? 32 : 20;
}

double _rosterRowHeight(
  MilitaryRosterRow row, {
  required bool compact,
  bool signed = false,
  bool legacy = false,
  bool includeBirligi = true,
  bool includeDiger = true,
}) {
  final fontRatio = signed ? 1.0 : 1.1;
  int lines(String text, double width) =>
      _rosterTextLines(text, width, fontRatio: fontRatio, legacy: legacy);
  final maxLines = [
    if (includeBirligi) lines(row.birligi, 114),
    lines(row.rutbe, 90),
    lines(row.adSoyad, 153),
    if (includeDiger) lines(row.diger, 126),
  ].reduce(math.max);
  final wrappedHeight = signed ? maxLines * 12.0 + 2 : maxLines * 13.2 + 1;
  return compact
      ? wrappedHeight
      : math.max(_excelRowHeightFor(row), wrappedHeight);
}

void _ensureMergedGroupHeight(
  Sheet sheet, {
  required int startRow,
  required int endRow,
  required String text,
  required double width,
  bool signed = false,
  bool legacy = false,
}) {
  if (endRow <= startRow || text.trim().isEmpty) return;
  final fontRatio = signed ? 1.0 : 1.1;
  final lines = _rosterTextLines(text, width, fontRatio: fontRatio, legacy: legacy);
  final needed = signed ? lines * 12.0 + 2 : lines * 13.2 + 1;
  var current = 0.0;
  for (var r = startRow; r <= endRow; r++) {
    current += sheet.getRowHeight(r);
  }
  if (current >= needed) return;
  final extraPerRow = (needed - current) / (endRow - startRow + 1);
  for (var r = startRow; r <= endRow; r++) {
    sheet.setRowHeight(r, sheet.getRowHeight(r) + extraPerRow);
  }
}

int _rosterTextLines(
  String text,
  double width, {
  double fontRatio = 1,
  bool legacy = false,
}) {
  // Estimate Calibri widths in points. The logical columns retain the same
  // widths after structural merges in the seven-column workbook grid.
  double glyphWidth(String c) {
    if ('ilI.,:;!| '.contains(c)) return 2.6;
    if ('MW@%ĞÖÜ'.contains(c)) return 9;
    if (c.toUpperCase() == c && c.toLowerCase() != c) return 6.8;
    return 5.2;
  }

  var count = 0;
  final space = 2.6 * fontRatio;
  for (final paragraph in text.split(legacy ? '\n' : RegExp(r'\r\n?|\n'))) {
    var used = 0.0;
    count++;
    for (final word in paragraph.split(' ')) {
      final wordWidth =
          word.split('').fold(0.0, (a, c) => a + glyphWidth(c)) * fontRatio;
      if (used > 0 && used + space + wordWidth > width) {
        count++;
        used = 0;
      }
      if (wordWidth > width) {
        final extraLines = (wordWidth / width).ceil() - 1;
        count += extraLines;
        used = legacy ? wordWidth % width : wordWidth - extraLines * width;
      } else {
        used += (used == 0 ? 0 : space) + wordWidth;
      }
    }
  }
  return count;
}

void _mergeAndSetOuterBorders(
  Sheet sheet, {
  required int startCol,
  required int startRow,
  required int endCol,
  required int endRow,
  required CellStyle baseStyle,
  Border? outerBorder,
}) {
  final border = outerBorder ?? _tableBorder;
  final isNone = outerBorder == _noneBorder;

  if (startCol != endCol || startRow != endRow) {
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: startCol, rowIndex: startRow),
      CellIndex.indexByColumnRow(columnIndex: endCol, rowIndex: endRow),
    );
  }

  final cellBorder = isNone ? _noneBorder : border;

  for (var r = startRow; r <= endRow; r++) {
    for (var c = startCol; c <= endCol; c++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
      );

      cell.cellStyle = CellStyle(
        bold: baseStyle.isBold,
        italic: baseStyle.isItalic,
        underline: baseStyle.underline,
        fontSize: baseStyle.fontSize,
        fontFamily: baseStyle.fontFamily,
        fontColorHex: baseStyle.fontColor,
        backgroundColorHex: baseStyle.backgroundColor,
        horizontalAlign: baseStyle.horizontalAlignment,
        verticalAlign: baseStyle.verticalAlignment,
        textWrapping: baseStyle.wrap,
        leftBorder: cellBorder,
        rightBorder: cellBorder,
        topBorder: cellBorder,
        bottomBorder: cellBorder,
      );
    }
  }
}

int _writeThreeBoxSummary({
  required Sheet sheet,
  required int startRow,
  required List<MilitaryRosterRow> rows,
  required CellStyle headerStyle,
  required CellStyle contentStyle,
}) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final summaries = _summaryGroups(l10n).map((group) {
    final groupRows = group.$2 == 'DIGER_TUM_PERSONEL'
        ? rows
            .where(
              (row) =>
                  row.groupCode != 'HAZIR_KITA' && row.groupCode != 'GULUSKUR',
            )
            .toList()
        : rows.where((row) => row.groupCode == group.$2).toList();
    return (
      group.$1,
      RankSummaryCounts.calculate(groupRows.map((row) => row.rutbe).toList()),
    );
  }).toList();

  const columnPairs = [(0, 1), (2, 3), (4, 5)];
  for (var index = 0; index < summaries.length; index++) {
    final pair = columnPairs[index];
    _writeMergedSummaryCell(
      sheet,
      row: startRow,
      startColumn: pair.$1,
      endColumn: pair.$2,
      value: summaries[index].$1,
      style: headerStyle,
    );
  }

  final detailRows =
      summaries.map((summary) => _rankSummaryLines(summary.$2)).toList();
  final maxRankLines = detailRows
      .map((lines) => lines.length)
      .fold<int>(0, (maximum, length) => length > maximum ? length : maximum);

  for (var index = 0; index < summaries.length; index++) {
    final pair = columnPairs[index];
    final lines = detailRows[index];
    for (var offset = 0; offset < maxRankLines; offset++) {
      _writeMergedSummaryCell(
        sheet,
        row: startRow + 1 + offset,
        startColumn: pair.$1,
        endColumn: pair.$2,
        value: offset < lines.length ? lines[offset] : '',
        style: contentStyle,
      );
    }
    _writeMergedSummaryCell(
      sheet,
      row: startRow + maxRankLines + 1,
      startColumn: pair.$1,
      endColumn: pair.$2,
      value: l10n.rosterBoxTotalCount(summaries[index].$2.totalCount),
      style: contentStyle,
    );
  }
  return startRow + maxRankLines + 1;
}

List<String> _rankSummaryLines(RankSummaryCounts counts) => [
      if (counts.subayCount > 0) 'SB. ${counts.subayCount}',
      if (counts.astsubayCount > 0) 'ASB. ${counts.astsubayCount}',
      if (counts.uzmanJandarmaCount > 0) 'UZM.J. ${counts.uzmanJandarmaCount}',
      if (counts.uzmanErbasCount > 0) 'J.UZM.ÇVŞ. ${counts.uzmanErbasCount}',
      if (counts.erCount > 0) 'ER/SÖZ.ER ${counts.erCount}',
    ];

void _writeMergedSummaryCell(
  Sheet sheet, {
  required int row,
  required int startColumn,
  required int endColumn,
  required String value,
  required CellStyle style,
}) {
  sheet
      .cell(CellIndex.indexByColumnRow(columnIndex: startColumn, rowIndex: row))
      .value = TextCellValue(
    value,
  );

  _mergeAndSetOuterBorders(
    sheet,
    startCol: startColumn,
    startRow: row,
    endCol: endColumn,
    endRow: row,
    baseStyle: style,
  );
}

List<int> _applyPrintSettings(
  List<int> bytes, {
  required String sheetName,
  required int endRow,
  required String endColumn,
  required String repeatHeaderRange,
  int? printScale,
  List<int> pageBreakRows = const [],
}) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final workbookFile = archive.findFile('xl/workbook.xml');
  if (workbookFile == null) return bytes;

  var workbookXml = utf8.decode(workbookFile.content as List<int>);
  workbookXml = workbookXml.replaceAll(
    RegExp(
      r'<definedName\b[^>]*\bname="_xlnm\.Print_Area"[^>]*>.*?</definedName>',
      dotAll: true,
    ),
    '',
  );
  workbookXml = workbookXml.replaceAll(
    RegExp(
      r'<definedName\b[^>]*\bname="_xlnm\.Print_Titles"[^>]*>.*?</definedName>',
      dotAll: true,
    ),
    '',
  );
  final escapedSheetName = MilitaryRosterExporter.escapeXml(sheetName.replaceAll("'", "''"));
  final printArea = '<definedName name="_xlnm.Print_Area" localSheetId="0">'
      "'$escapedSheetName'!\$A\$1:\$$endColumn\$$endRow"
      '</definedName>';
  final printTitles = '<definedName name="_xlnm.Print_Titles" localSheetId="0">'
      "'$escapedSheetName'!$repeatHeaderRange"
      '</definedName>';
  if (workbookXml.contains('<definedNames/>')) {
    workbookXml = workbookXml.replaceFirst(
      '<definedNames/>',
      '<definedNames>$printArea$printTitles</definedNames>',
    );
  } else if (workbookXml.contains('</definedNames>')) {
    workbookXml = workbookXml.replaceFirst(
      '</definedNames>',
      '$printArea$printTitles</definedNames>',
    );
  } else {
    final definedNames = '<definedNames>$printArea$printTitles</definedNames>';
    workbookXml = workbookXml.contains('<calcPr')
        ? workbookXml.replaceFirst('<calcPr', '$definedNames<calcPr')
        : workbookXml.replaceFirst('</workbook>', '$definedNames</workbook>');
  }

  final workbookBytes = utf8.encode(workbookXml);
  archive.addFile(
    ArchiveFile('xl/workbook.xml', workbookBytes.length, workbookBytes),
  );

  final worksheetFile = archive.files.cast<ArchiveFile?>().firstWhere(
        (file) =>
            file != null &&
            file.name.startsWith('xl/worksheets/sheet') &&
            file.name.endsWith('.xml'),
        orElse: () => null,
      );
  if (worksheetFile != null) {
    var worksheetXml = utf8.decode(worksheetFile.content as List<int>);
    worksheetXml = worksheetXml.replaceFirstMapped(
      RegExp(r'<sheetView\b([^>]*)/>'),
      (match) {
        final attributes = (match.group(1) ?? '').trimRight();
        if (attributes.contains('showGridLines=')) {
          return match.group(0)!.replaceFirst(
                RegExp(r'showGridLines="[^"]*"'),
                'showGridLines="0"',
              );
        }
        return '<sheetView$attributes showGridLines="0"/>';
      },
    );
    worksheetXml = worksheetXml.replaceFirst(
      RegExp(r'<pageMargins\b[^>]*/>'),
      '<pageMargins left="0.25" right="0.25" top="0.35" bottom="0.35" '
      'header="0.15" footer="0.15"/>'
      '<pageSetup paperSize="9" orientation="portrait" '
      '${printScale == null ? 'fitToWidth="1" fitToHeight="1"' : 'scale="$printScale"'}/>',
    );
    if (!worksheetXml.contains('<printOptions')) {
      worksheetXml = worksheetXml.replaceFirst(
        '<pageMargins',
        '<printOptions horizontalCentered="1" gridLines="0"/>'
            '<pageMargins',
      );
    }
    if (!worksheetXml.contains('<sheetPr')) {
      worksheetXml = worksheetXml.replaceFirstMapped(
        RegExp(r'<worksheet\b[^>]*>'),
        (match) =>
            '${match.group(0)}<sheetPr><pageSetUpPr fitToPage="${printScale == null ? 1 : 0}"/>'
            '</sheetPr>',
      );
    }
    if (pageBreakRows.isNotEmpty) {
      final breaks = pageBreakRows
          .map((row) => '<brk id="$row" min="0" max="16383" man="1"/>')
          .join();
      worksheetXml = worksheetXml.replaceFirst(
        '</worksheet>',
        '<rowBreaks count="${pageBreakRows.length}" manualBreakCount="${pageBreakRows.length}">$breaks</rowBreaks></worksheet>',
      );
    }
    final worksheetBytes = utf8.encode(worksheetXml);
    archive.addFile(
      ArchiveFile(worksheetFile.name, worksheetBytes.length, worksheetBytes),
    );
  }
  return ZipEncoder().encode(archive) ?? bytes;
}

bool _sameBirlik(String first, String second) {
  String normalize(String value) => value
      .trim()
      .toUpperCase()
      .replaceAll('İ', 'I')
      .replaceAll(RegExp(r'\s+'), ' ');
  return normalize(first) == normalize(second);
}

int _writeRosterSignatures(
  Sheet sheet,
  int startRow,
  List<RosterSigner> signers, {
  required bool growRows,
}) {
  final style = CellStyle(
    fontSize: 10,
    fontFamily: getFontFamily(FontFamily.Calibri),
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
  );
  final rowHeights = [18.0, 28.0, 18.0, 18.0, 18.0];
  for (var index = 0; index < signers.length; index++) {
    final signer = signers[index];
    final column = index == 0 ? 0 : 4;
    final width = index == 0 ? 170.0 : 126.0;
    final lines = [signer.title, '', signer.name, signer.rank, signer.role];
    for (var offset = 0; offset < lines.length; offset++) {
      if (growRows) {
        final wrappedHeight = _rosterTextLines(lines[offset], width) * 12.0 + 2;
        rowHeights[offset] = math.max(rowHeights[offset], wrappedHeight);
      }
      if (index == 0) {
        sheet.merge(
          CellIndex.indexByColumnRow(
            columnIndex: 0,
            rowIndex: startRow + offset,
          ),
          CellIndex.indexByColumnRow(
            columnIndex: 1,
            rowIndex: startRow + offset,
          ),
        );
      }
      sheet.cell(
        CellIndex.indexByColumnRow(
          columnIndex: column,
          rowIndex: startRow + offset,
        ),
      )
        ..value = TextCellValue(lines[offset])
        ..cellStyle = style;
    }
  }
  for (var offset = 0; offset < 5; offset++) {
    sheet.setRowHeight(startRow + offset, rowHeights[offset]);
  }
  return startRow + 4;
}
