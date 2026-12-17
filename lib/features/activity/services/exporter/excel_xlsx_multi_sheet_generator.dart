part of 'excel_xlsx_generator.dart';

class MultiSheetRosterDay {
  const MultiSheetRosterDay({
    required this.sheetName,
    required this.faaliyetAdi,
    required this.tarih,
    required this.rows,
    this.timeRange,
  });

  final String sheetName;
  final String faaliyetAdi;
  final String tarih;
  final List<MilitaryRosterRow> rows;
  final String? timeRange;
}

List<int> _generateMultiSheetMilitaryExcelBytes({
  required List<MultiSheetRosterDay> days,
  bool mergeCells = false,
  bool includeSignatures = true,
  List<RosterSigner> signers = heybetRosterSigners,
  required bool paginateForPrint,
}) {
  if (days.isEmpty) return <int>[];

  final output = Excel.createExcel();
  final builtList = <_BuiltRosterSheet>[];
  final usedNamesUpper = <String>{};

  for (var idx = 0; idx < days.length; idx++) {
    final day = days[idx];
    var baseName = day.sheetName
        .replaceAll(RegExp(r'[:\\/?*\[\]]'), '')
        .replaceAll(RegExp(r"^'+|'+$"), '')
        .trim();
    if (baseName.isEmpty) baseName = 'Liste_${idx + 1}';
    if (baseName.length > 31) baseName = baseName.substring(0, 31).trim();
    if (baseName.isEmpty) baseName = 'Liste_${idx + 1}';

    var safeName = baseName;
    var suffix = 2;
    while (!usedNamesUpper.add(safeName.toUpperCase())) {
      final tag = '_$suffix';
      final maxPrefixLen = 31 - tag.length;
      final prefix = baseName.length > maxPrefixLen
          ? baseName.substring(0, maxPrefixLen).trim()
          : baseName;
      safeName = '$prefix$tag';
      suffix++;
    }

    final built = _buildMilitaryRosterSheet(
      faaliyetAdi: day.faaliyetAdi,
      tarih: day.tarih,
      rows: day.rows,
      customSheetName: safeName,
      mergeCells: mergeCells,
      includeSignatures: includeSignatures,
      signers: signers,
      timeRange: day.timeRange,
      paginateForPrint: paginateForPrint,
    );
    final target = output[safeName];
    _copyRosterLayoutToSheet(
      source: built.sheet,
      target: target,
      summaryStartRow: built.summaryStartRow,
      pageBreakRows: built.pageBreakRows,
    );
    builtList.add(built);
  }

  output.setDefaultSheet(builtList.first.sheetName);
  if (output.tables.containsKey('Sheet1') &&
      !usedNamesUpper.contains('SHEET1')) {
    output.delete('Sheet1');
  }

  final encoded = output.encode();
  if (encoded == null) {
    throw StateError('Failed to encode multi-sheet Excel workbook');
  }
  return _applyMultiSheetPrintSettings(encoded, builtList);
}

List<int> _applyMultiSheetPrintSettings(
  List<int> bytes,
  List<_BuiltRosterSheet> sheets,
) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final workbookFile = archive.findFile('xl/workbook.xml');
  if (workbookFile == null) return bytes;

  var workbookXml = utf8.decode(workbookFile.content as List<int>);
  workbookXml = workbookXml.replaceAll(
    RegExp(
      r'<definedName\b[^>]*\bname="_xlnm\.Print_(Area|Titles)"[^>]*>.*?</definedName>',
      dotAll: true,
    ),
    '',
  );

  final definedBuffer = StringBuffer();
  for (var i = 0; i < sheets.length; i++) {
    final s = sheets[i];
    final escaped =
        MilitaryRosterExporter.escapeXml(s.sheetName.replaceAll("'", "''"));
    definedBuffer
      ..write('<definedName name="_xlnm.Print_Area" localSheetId="$i">')
      ..write("'$escaped'!\$A\$1:\$G\$${s.lastPrintRowNumber}")
      ..write('</definedName>')
      ..write('<definedName name="_xlnm.Print_Titles" localSheetId="$i">')
      ..write("'$escaped'!\$1:\$2")
      ..write('</definedName>');
  }
  final allDefined = definedBuffer.toString();
  if (workbookXml.contains('<definedNames/>')) {
    workbookXml = workbookXml.replaceFirst(
      '<definedNames/>',
      '<definedNames>$allDefined</definedNames>',
    );
  } else if (workbookXml.contains('</definedNames>')) {
    workbookXml = workbookXml.replaceFirst(
      '</definedNames>',
      '$allDefined</definedNames>',
    );
  } else {
    final block = '<definedNames>$allDefined</definedNames>';
    workbookXml = workbookXml.contains('<calcPr')
        ? workbookXml.replaceFirst('<calcPr', '$block<calcPr')
        : workbookXml.replaceFirst('</workbook>', '$block</workbook>');
  }

  final workbookBytes = utf8.encode(workbookXml);
  archive.addFile(
    ArchiveFile('xl/workbook.xml', workbookBytes.length, workbookBytes),
  );

  for (var i = 0; i < sheets.length; i++) {
    final s = sheets[i];
    final wsPath = 'xl/worksheets/sheet${i + 1}.xml';
    final wsFile = archive.findFile(wsPath);
    if (wsFile == null) continue;
    var wsXml = utf8.decode(wsFile.content as List<int>);
    wsXml = wsXml.replaceFirstMapped(
      RegExp(r'<sheetView\b([^>]*)/>'),
      (m) {
        final attrs = (m.group(1) ?? '').trimRight();
        if (attrs.contains('showGridLines=')) {
          return m.group(0)!.replaceFirst(
                RegExp(r'showGridLines="[^"]*"'),
                'showGridLines="0"',
              );
        }
        return '<sheetView$attrs showGridLines="0"/>';
      },
    );
    wsXml = wsXml.replaceFirst(
      RegExp(r'<pageMargins\b[^>]*/>'),
      '<pageMargins left="0.25" right="0.25" top="0.35" bottom="0.35" '
      'header="0.15" footer="0.15"/>'
      '<pageSetup paperSize="9" orientation="portrait" '
      '${s.printScale == null ? 'fitToWidth="1" fitToHeight="1"' : 'scale="${s.printScale}"'}/>',
    );
    if (!wsXml.contains('<printOptions')) {
      wsXml = wsXml.replaceFirst(
        '<pageMargins',
        '<printOptions horizontalCentered="1" gridLines="0"/><pageMargins',
      );
    }
    if (!wsXml.contains('<sheetPr')) {
      wsXml = wsXml.replaceFirstMapped(
        RegExp(r'<worksheet\b[^>]*>'),
        (m) =>
            '${m.group(0)}<sheetPr><pageSetUpPr fitToPage="${s.printScale == null ? 1 : 0}"/></sheetPr>',
      );
    }
    if (s.pageBreakRows.isNotEmpty) {
      final breaks = s.pageBreakRows
          .map((row) => '<brk id="$row" min="0" max="16383" man="1"/>')
          .join();
      wsXml = wsXml.replaceFirst(
        '</worksheet>',
        '<rowBreaks count="${s.pageBreakRows.length}" manualBreakCount="${s.pageBreakRows.length}">$breaks</rowBreaks></worksheet>',
      );
    }
    final wsBytes = utf8.encode(wsXml);
    archive.addFile(ArchiveFile(wsPath, wsBytes.length, wsBytes));
  }

  return ZipEncoder().encode(archive) ?? bytes;
}
