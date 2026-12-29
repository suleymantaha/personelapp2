import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:personelapp2/core/theme/document_palette.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:xml/xml.dart';

import 'watch_export_data.dart';

const _maxCalendarChunkLines = 18;
const _maxCalendarLineRunes = 18;
const _calendarLineHeightPt = 18.0;
const _calendarRowPaddingPt = 12.0;

/// Builds an offline workbook with a monthly calendar and all assignments.
Uint8List generateWatchExcel(WatchExportData data) {
  final workbook = Excel.createExcel();
  final calendar = workbook[data.calendarLabel];
  final details = workbook[data.detailLabel];
  workbook.setDefaultSheet(data.calendarLabel);
  if (data.calendarLabel != 'Sheet1' && data.detailLabel != 'Sheet1') {
    workbook.delete('Sheet1');
  }

  final border = Border(
    borderStyle: BorderStyle.Thin,
    borderColorHex: ExcelColor.fromHexString(DocumentPalette.gridHex),
  );
  CellStyle style({bool bold = false, String? background}) => CellStyle(
        fontFamily: getFontFamily(FontFamily.Arial),
        fontSize: 11,
        bold: bold,
        horizontalAlign: HorizontalAlign.Left,
        verticalAlign: VerticalAlign.Top,
        textWrapping: TextWrapping.WrapText,
        backgroundColorHex:
            ExcelColor.fromHexString(background ?? DocumentPalette.paperHex),
        leftBorder: border,
        rightBorder: border,
        topBorder: border,
        bottomBorder: border,
      );
  final normal = style();
  final header = style(bold: true, background: DocumentPalette.tableHeaderHex);
  final marked = style(bold: true, background: DocumentPalette.dutyHex);
  final title =
      style(bold: true, background: DocumentPalette.titleBackgroundHex);

  void write(Sheet sheet, int column, int row, String value, CellStyle style) {
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row))
      ..value = TextCellValue(value)
      ..cellStyle = style;
  }

  void heading(Sheet sheet, int columns) {
    for (final row in [0, 1]) {
      for (var column = 0; column < columns; column++) {
        write(sheet, column, row, '', row == 0 ? title : normal);
      }
      write(sheet, 0, row, row == 0 ? data.title : data.legend,
          row == 0 ? title : normal);
      if (columns > 1) {
        sheet.merge(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
          CellIndex.indexByColumnRow(columnIndex: columns - 1, rowIndex: row),
        );
      }
      sheet.setRowHeight(row, row == 0 ? 32 : 28);
    }
  }

  heading(calendar, 7);
  for (var column = 0; column < data.weekdays.length; column++) {
    calendar.setColumnWidth(column, 22);
    write(calendar, column, 3, data.weekdays[column], header);
  }
  calendar.setRowHeight(3, 25);
  var calendarRow = 4;
  for (final week in data.weeks) {
    final days = week.map(_calendarLines).toList();
    // One repeated day heading plus at most 18 body lines stays below Excel's
    // 409.5 pt row limit, even for weeks with many assignments.
    final chunks = days.fold<int>(1, (count, lines) {
      final needed =
          (lines.length - 1 + _maxCalendarChunkLines - 1) ~/
              _maxCalendarChunkLines;
      return needed > count ? needed : count;
    });
    for (var chunk = 0; chunk < chunks; chunk++) {
      var heightLines = 1;
      for (var day = 0; day < days.length; day++) {
        final lines = days[day];
        final content = [
          lines.first,
          ...lines
              .skip(1 + chunk * _maxCalendarChunkLines)
              .take(_maxCalendarChunkLines),
        ];
        if (content.length > heightLines) heightLines = content.length;
        write(calendar, day, calendarRow, content.join('\n'),
            week[day].contains('*') ? marked : normal);
      }
      calendar.setRowHeight(
        calendarRow++,
        heightLines * _calendarLineHeightPt + _calendarRowPaddingPt,
      );
    }
  }

  heading(details, data.headers.length);

  for (var column = 0; column < data.headers.length; column++) {
    details.setColumnWidth(column, column == 0 ? 22 : 32);
    write(details, column, 3, data.headers[column], header);
  }
  details.setRowHeight(3, 25);
  for (var row = 0; row < data.rows.length; row++) {
    for (var column = 0; column < data.rows[row].length; column++) {
      write(details, column, row + 4, data.rows[row][column], normal);
    }
  }
  final encoded = workbook.encode();
  if (encoded == null) {
    throw StateError(
      lookupAppLocalizations(const Locale('tr')).watchExcelEncodeError,
    );
  }
  return _addDetailFilter(encoded, data);
}

List<String> _calendarLines(String text) {
  final result = <String>[];
  for (final line in text.split('\n')) {
    var remaining = line;
    // Reserve room for wide uppercase letters in the 22-character columns.
    while (remaining.runes.length > _maxCalendarLineRunes) {
      final prefix =
          String.fromCharCodes(remaining.runes.take(_maxCalendarLineRunes));
      final space = prefix.lastIndexOf(' ');
      final end = space > 0 ? space : prefix.length;
      result.add(remaining.substring(0, end));
      remaining = remaining.substring(end).trimLeft();
    }
    result.add(remaining);
  }
  return result;
}

Uint8List _addDetailFilter(List<int> bytes, WatchExportData data) {
  final archive = ZipDecoder().decodeBytes(bytes);
  XmlDocument read(String path) => XmlDocument.parse(
      utf8.decode(archive.findFile(path)!.content as List<int>));
  final sheet = read('xl/workbook.xml')
      .findAllElements('sheet')
      .singleWhere((sheet) => sheet.getAttribute('name') == data.detailLabel);
  final relationshipId = sheet.attributes
      .singleWhere((attribute) => attribute.name.local == 'id')
      .value;
  final relationship = read('xl/_rels/workbook.xml.rels')
      .findAllElements('Relationship')
      .singleWhere((element) => element.getAttribute('Id') == relationshipId);
  final target = relationship.getAttribute('Target')!;
  final path = target.startsWith('/') ? target.substring(1) : 'xl/$target';
  final document = read(path);
  final sheetData = document.findAllElements('sheetData').single;
  // CT_Worksheet places autoFilter after sheetData and before mergeCells.
  document.rootElement.children.insert(
      document.rootElement.children.indexOf(sheetData) + 1,
      XmlElement(XmlName('autoFilter'), [
        XmlAttribute(XmlName('ref'),
            'A4:${String.fromCharCode(64 + data.headers.length)}${data.rows.length + 4}'),
      ]));
  final filtered = utf8.encode(document.toXmlString());
  archive.addFile(ArchiveFile(path, filtered.length, filtered));
  final reencoded = ZipEncoder().encode(archive);
  if (reencoded == null) {
    throw StateError(
      lookupAppLocalizations(const Locale('tr')).watchExcelArchiveEncodeError,
    );
  }
  return Uint8List.fromList(reencoded);
}
