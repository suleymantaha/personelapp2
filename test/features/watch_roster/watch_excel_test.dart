import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/watch_roster/services/watch_excel.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
// ignore: depend_on_referenced_packages
import 'package:xml/xml.dart';

WatchExportData fixture({bool empty = false, List<List<String>>? weeks}) =>
    WatchExportData(
      title: 'Aralık 2026 nöbet çizelgesi',
      legend: '* Görevli personel',
      calendarLabel: 'Takvim',
      detailLabel: 'Ayrıntılar',
      weekdays: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      headers: const ['Tarih', 'Nöbet', 'Faaliyet', 'Personel', 'Tim'],
      weeks: weeks ??
          const [
            ['', '1\n* Gece\nİpek Şahin', '2', '3', '4', '5', '6'],
            ['7', '8', '9', '10', '11', '12', '13'],
          ],
      rows: empty
          ? const []
          : const [
              ['01.12.2026', 'Gece', 'Devriye', 'İpek Şahin', 'Tim 1'],
              ['01.12.2026', '=1+1', 'Kontrol', 'Ömer Çelik', 'Tim 2'],
            ],
    );

String value(Sheet sheet, String address) =>
    sheet.cell(CellIndex.indexByString(address)).value?.toString() ?? '';

void main() {
  test('wraps long calendar lines without losing Unicode text', () {
    final name = List.filled(80, 'Ş').join();
    final calendar = Excel.decodeBytes(generateWatchExcel(fixture(weeks: [
      ['1 *\n$name', '2', '3', '4', '5', '6', '7'],
    ])))['Takvim'];
    final lines = value(calendar, 'A5').split('\n');
    expect(lines.skip(1).join(), name);
    expect(lines.every((line) => line.runes.length <= 18), isTrue);
    expect(calendar.getRowHeight(4), greaterThan(72));
  });

  test('expands multiline calendar weeks and splits crowded weeks safely', () {
    final names = List.generate(70, (i) => 'Person $i');
    final bytes = generateWatchExcel(fixture(weeks: [
      ['1 *\nDuty\n${names.join('\n')}', '2', '3', '4', '5', '6', '7'],
      ['8', '9', '10', '11', '12', '13', '14'],
    ]));
    final calendar = Excel.decodeBytes(bytes)['Takvim'];
    expect(calendar.maxRows, greaterThan(6));
    final contents = [
      for (var row = 4; row < calendar.maxRows; row++)
        value(calendar, 'A${row + 1}'),
    ].join('\n');
    for (final name in names) {
      expect(contents.split('\n'), contains(name));
    }
    final archive = ZipDecoder().decodeBytes(bytes);
    final document = archive.files
        .where((file) =>
            RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(file.name))
        .map(
            (file) => XmlDocument.parse(utf8.decode(file.content as List<int>)))
        .singleWhere((sheet) => sheet.findAllElements('autoFilter').isEmpty);
    for (final row in document
        .findAllElements('row')
        .where((row) => int.parse(row.getAttribute('r')!) >= 5)) {
      expect(double.parse(row.getAttribute('ht')!), lessThanOrEqualTo(409.5));
    }
    final first = document
        .findAllElements('row')
        .firstWhere((row) => row.getAttribute('r') == '5');
    expect(double.parse(first.getAttribute('ht')!), greaterThan(72));
  });

  test('exports localized calendar and every assignment in detail sheet', () {
    final workbook = Excel.decodeBytes(generateWatchExcel(fixture()));
    expect(workbook.tables.keys, ['Takvim', 'Ayrıntılar']);
    final calendar = workbook['Takvim'];
    expect(value(calendar, 'A1'), 'Aralık 2026 nöbet çizelgesi');
    expect(value(calendar, 'A2'), '* Görevli personel');
    expect(value(calendar, 'A4'), 'Pzt');
    expect(value(calendar, 'G4'), 'Paz');
    expect(value(calendar, 'A5'), '');
    expect(value(calendar, 'B5'), '1\n* Gece\nİpek Şahin');
    expect(value(calendar, 'G6'), '13');
    expect(
        calendar.cell(CellIndex.indexByString('B5')).cellStyle?.isBold, isTrue);
    final details = workbook['Ayrıntılar'];
    expect(value(details, 'A1'), 'Aralık 2026 nöbet çizelgesi');
    expect(value(details, 'A4'), 'Tarih');
    expect(value(details, 'E4'), 'Tim');
    expect(value(details, 'D5'), 'İpek Şahin');
    expect(value(details, 'D6'), 'Ömer Çelik');
    expect(value(details, 'E6'), 'Tim 2');
    expect(details.cell(CellIndex.indexByString('B6')).value,
        isA<TextCellValue>());
    expect(value(details, 'B6'), '=1+1');
  });

  test('exports an empty month with headings and calendar intact', () {
    final workbook =
        Excel.decodeBytes(generateWatchExcel(fixture(empty: true)));
    expect(value(workbook['Takvim'], 'B5'), contains('* Gece'));
    final details = workbook['Ayrıntılar'];
    expect(details.maxRows, 4);
    expect(value(details, 'D4'), 'Personel');
    expect(value(details, 'D5'), isEmpty);
  });

  test('adds detail autofilter and lets wrapped data rows fit their text', () {
    final archive = ZipDecoder().decodeBytes(generateWatchExcel(fixture()));
    final worksheets = archive.files
        .where((file) =>
            RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(file.name))
        .map((file) =>
            XmlDocument.parse(utf8.decode(file.content as List<int>)));
    final details = worksheets
        .singleWhere((sheet) => sheet.findAllElements('autoFilter').isNotEmpty);
    expect(details.findAllElements('autoFilter').single.getAttribute('ref'),
        'A4:E6');
    for (final row in details
        .findAllElements('row')
        .where((row) => int.parse(row.getAttribute('r')!) >= 5)) {
      expect(row.getAttribute('customHeight'), isNull);
      expect(row.getAttribute('ht'), isNull);
    }
  });
}
