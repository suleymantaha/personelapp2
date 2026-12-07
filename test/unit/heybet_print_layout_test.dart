import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';

List<MilitaryRosterRow> roster(int count) => List.generate(
      count,
      (i) => MilitaryRosterRow(
        sNu: i + 1,
        birligi: 'J.Komd.Öz.Hrk.Tb.Klığı',
        rutbe: 'J.Uzm.Çvş.',
        adSoyad: 'Personel ${i + 1}',
        diger: '',
      ),
    );

void main() {
  test('signed Excel puts centered signatures at left and right edges', () {
    final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
      faaliyetAdi: 'Seçilen Kartlar',
      tarih: '2026-10-06',
      rows: roster(1),
      mergeCells: false,
      includeSignatures: true,
    );
    final sheet = Excel.decodeBytes(bytes)['İsim Listesi'];
    final row = sheet.rows.singleWhere(
      (r) => r.any((c) => c?.value?.toString() == 'TANZİM EDEN'),
    );
    expect(row.first?.value?.toString(), 'TANZİM EDEN');
    expect(row[6]?.value?.toString(), 'TASDİK EDEN');
  });
  test('signed Excel includes time range in header when provided', () {
    final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
      faaliyetAdi: 'Heybet',
      tarih: '2026-10-01',
      rows: roster(1),
      timeRange: '06.00-08.00',
    );
    final sheet = Excel.decodeBytes(bytes)['İsim Listesi'];
    final title = sheet.cell(CellIndex.indexByString('A1')).value.toString();
    expect(
      title,
      contains('(06.00-08.00 SAATLERİ ARASI)'),
    );
  });
  test(
    'Excel prints personnel and signatures but keeps totals outside print area',
    () {
      final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
        faaliyetAdi: 'Heybet',
        tarih: '2026-10-06',
        rows: roster(95),
        mergeCells: false,
        includeSignatures: true,
      );
      if (Platform.environment['CI'] == 'true') {
        Directory('build/heybet-previews').createSync(recursive: true);
        File('build/heybet-previews/heybet-95.xlsx').writeAsBytesSync(bytes);
      }
      final sheet = Excel.decodeBytes(bytes)['İsim Listesi'];
      final values = sheet.rows
          .map((r) => r.map((c) => c?.value?.toString() ?? '').join('|'))
          .toList();
      final tanzim = values.indexWhere((r) => r.contains('TANZİM EDEN'));
      final ihsan = values.indexWhere((r) => r.contains('İhsan DAĞLI'));
      final serdar = values.indexWhere((r) => r.contains('Serdar YILDIZ'));
      final total = values.indexWhere((r) => r.contains('Toplam'));
      expect(tanzim, greaterThan(95));
      expect(ihsan, greaterThan(tanzim));
      expect(serdar, ihsan);
      expect(values.join('\n'), contains('Eğt.Hrk. ve İsth.Ks.A'));
      expect(values.join('\n'), contains('J.Komd.Öz.Hrk.Tb.K.'));
      final zip = ZipDecoder().decodeBytes(bytes);
      final workbook = utf8.decode(
        zip.findFile('xl/workbook.xml')!.content as List<int>,
      );
      final area = RegExp(r'name="_xlnm.Print_Area"[^>]*>(.*?)<')
          .firstMatch(workbook)!
          .group(1)!;
      final lastRow = int.parse(
        RegExp(r'\$G\$(\d+)').firstMatch(area)!.group(1)!,
      );
      expect(lastRow, greaterThan(ihsan + 1));
      expect(lastRow, lessThan(total + 1));
      expect(values.take(lastRow).join('\n'), isNot(contains('Toplam')));
    },
  );

  test(
    'signed Excel fits 48 personnel onto a single A4 page without breaks',
    () {
      final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
        faaliyetAdi: 'Heybet',
        tarih: '2026-10-06',
        rows: roster(48),
        mergeCells: false,
        includeSignatures: true,
      );
      final zip = ZipDecoder().decodeBytes(bytes);
      final xml = utf8.decode(
        zip.findFile('xl/worksheets/sheet1.xml')!.content as List<int>,
      );
      expect(xml, contains('<pageSetUpPr fitToPage="1"/>'));
      expect(xml, contains('fitToWidth="1" fitToHeight="1"'));
      expect(xml, isNot(contains('<rowBreaks')));
    },
  );

  test(
    'signed Excel expands multiline names and protects signature pagination',
    () {
      final rows = roster(50);
      rows[0] = MilitaryRosterRow(
        sNu: 1,
        birligi: rows[0].birligi,
        rutbe: 'J.Uzm.Çvş.',
        adSoyad: 'UZUN BİRİNCİ SATIR\nİKİNCİ SATIR\nÜÇÜNCÜ SATIR\nSONSATIR',
        diger: '',
      );
      final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
        faaliyetAdi: 'Heybet',
        tarih: '2026-10-06',
        rows: rows,
        mergeCells: false,
        includeSignatures: true,
      );
      final zip = ZipDecoder().decodeBytes(bytes);
      final xml = utf8.decode(
        zip.findFile('xl/worksheets/sheet1.xml')!.content as List<int>,
      );
      final height = double.parse(
        RegExp(r'<row[^>]*r="3"[^>]*\bht="([^"]+)"').firstMatch(xml)!.group(1)!,
      );
      expect(height, greaterThanOrEqualTo(50));
      if (Platform.environment['CI'] == 'true') {
        Directory('build/heybet-previews').createSync(recursive: true);
        File('build/heybet-previews/heybet-long.xlsx').writeAsBytesSync(bytes);
      }
      expect(xml, contains('<rowBreaks'));
      expect(xml, contains('man="1"'));
      expect(xml, contains('scale="90"'));
    },
  );

  test('ordinary Excel retains existing output without Heybet signers', () {
    final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
      faaliyetAdi: 'Devriye',
      tarih: '2026-10-06',
      rows: roster(1),
    );
    final text = Excel.decodeBytes(bytes)['İsim Listesi']
        .rows
        .expand((r) => r)
        .map((c) => c?.value?.toString() ?? '')
        .join('\n');
    expect(text, isNot(contains('İhsan DAĞLI')));
  });

  for (final count in [48, 55, 95, 100]) {
    test('signed Excel renderer fixture $count', () {
      if (Platform.environment['CI'] != 'true') return;
      Directory('build/heybet-previews').createSync(recursive: true);
      final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
        faaliyetAdi: 'Heybet',
        tarih: '2026-10-06',
        rows: roster(count),
        mergeCells: false,
        includeSignatures: true,
      );
      File('build/heybet-previews/heybet-$count.xlsx').writeAsBytesSync(bytes);
    });
  }

  testWidgets('signed PDF long text renderer fixture', (tester) async {
    final rows = roster(1);
    rows[0] = MilitaryRosterRow(
      sNu: 1,
      birligi: rows[0].birligi,
      rutbe: 'J.Uzm.Çvş.',
      adSoyad: 'BİRİNCİ\nİKİNCİ\nÜÇÜNCÜ\nSONSATIR',
      diger: '',
    );
    final pdf = await PdfRosterExporter.generateRosterPdf(
      faaliyetAdi: 'Heybet',
      tarih: '2026-10-06',
      rows: rows,
      includeSignatures: true,
    );
    if (Platform.environment['CI'] == 'true') {
      Directory('build/heybet-previews').createSync(recursive: true);
      File('build/heybet-previews/heybet-long.pdf')
          .writeAsBytesSync(await pdf.save());
    }
  });

  for (final count in [0, 1, 32, 33, 95, 100, 120]) {
    testWidgets(
      'signed PDF paginates $count rows without an extra summary page',
      (tester) async {
        final pdf = await PdfRosterExporter.generateRosterPdf(
          faaliyetAdi: 'Heybet',
          tarih: '2026-10-06',
          rows: roster(count),
          includeSignatures: true,
        );
        final bytes = await pdf.save();
        if (Platform.environment['CI'] == 'true' && count >= 95) {
          Directory('build/heybet-previews').createSync(recursive: true);
          File('build/heybet-previews/heybet-$count.pdf')
              .writeAsBytesSync(bytes);
        }
        expect(bytes, isNotEmpty);
        if (count == 95 || count == 100) {
          expect(pdf.document.pdfPageList.pages.length, 2);
        }
        if (count <= 33) expect(pdf.document.pdfPageList.pages.length, 1);
      },
    );
  }
}
