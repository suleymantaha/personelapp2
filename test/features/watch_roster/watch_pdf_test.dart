import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
import 'package:personelapp2/features/watch_roster/services/watch_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('calendar and details use separate landscape A4 pages', () async {
    final bytes = await generateWatchPdf(_data(1));
    final source = latin1.decode(bytes);
    expect(source, startsWith('%PDF'));
    expect(_pageCount(source), 2);
    final boxes = RegExp(r'/MediaBox\s*\[([^\]]+)\]').allMatches(source);
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      final dimensions = box.group(1)!.trim().split(RegExp(r'\s+'));
      expect(
          double.parse(dimensions[2]), closeTo(PdfPageFormat.a4.height, .01));
      expect(double.parse(dimensions[3]), closeTo(PdfPageFormat.a4.width, .01));
    }
  });

  test('many multiline details paginate without losing the calendar', () async {
    final bytes = await generateWatchPdf(_data(180, multiline: true));
    expect(_pageCount(latin1.decode(bytes)), greaterThan(3));
    if (const bool.fromEnvironment('WATCH_PDF_ARTIFACTS')) {
      Directory('build/watch-pdf').createSync(recursive: true);
      File('build/watch-pdf/monthly.pdf').writeAsBytesSync(bytes);
    }
  });

  test('empty assignments still include calendar and detail headings',
      () async {
    final bytes = await generateWatchPdf(_data(0));
    expect(_pageCount(latin1.decode(bytes)), 2);
  });
}

int _pageCount(String source) =>
    RegExp(r'/Type\s*/Page\b').allMatches(source).length;

WatchExportData _data(int count, {bool multiline = false}) => WatchExportData(
      title: 'Aralık 2026 Aylık Nöbet Çizelgesi',
      legend: '* Görevli gün',
      calendarLabel: 'Aylık takvim',
      detailLabel: 'Görev ayrıntıları',
      weekdays: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      headers: const ['Tarih', 'Görev', 'Faaliyet', 'Personel', 'Tim'],
      weeks: List.generate(
          6,
          (week) => List.generate(7, (day) {
                final date = week * 7 + day;
                return date >= 1 && date <= 31
                    ? '$date${date == 5 ? '*' : ''}'
                    : '';
              })),
      rows: List.generate(
          count,
          (index) => [
                '${index % 31 + 1}.12.2026',
                multiline
                    ? 'Birinci görev\nİkinci görev\nÜçüncü görev'
                    : 'Nöbet',
                'Sentetik faaliyet ${index + 1}',
                'Örnek Personel ${index + 1}',
                '1. Tim',
              ]),
    );
