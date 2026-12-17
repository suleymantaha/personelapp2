import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/core/utils/military_rank_normalizer.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/utils/turkish_date_helper.dart';
import 'package:personelapp2/features/activity/domain/heybet_shift.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/domain/parser/personnel_search_service.dart';
import 'package:personelapp2/features/activity/services/exporter/excel_xlsx_generator.dart';
import 'package:personelapp2/features/activity/services/exporter/excel_xml_generator.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_activity_converter.dart';

void main() {
  group('Paket 1: Critical fixes', () {
    test('K-1: MilitaryRankNormalizer does not strip Er/Alb from person names',
        () {
      final erdem = MilitaryRankNormalizer.extractRankAndName('Erdem Yılmaz');
      expect(erdem.hasRank, isFalse);
      expect(erdem.cleanName, 'Erdem Yılmaz');

      final erkan = MilitaryRankNormalizer.extractRankAndName('Erkan Demir');
      expect(erkan.hasRank, isFalse);
      expect(erkan.cleanName, 'Erkan Demir');

      final albayrak =
          MilitaryRankNormalizer.extractRankAndName('Albayrak Mehmet');
      expect(albayrak.hasRank, isFalse);
      expect(albayrak.cleanName, 'Albayrak Mehmet');

      final realRank =
          MilitaryRankNormalizer.extractRankAndName('J.Uzm.Çvş. Ahmet Kaya');
      expect(realRank.hasRank, isTrue);
      expect(realRank.cleanName, 'Ahmet Kaya');

      final realEr = MilitaryRankNormalizer.extractRankAndName('Er Ali Veli');
      expect(realEr.hasRank, isTrue);
      expect(realEr.cleanName, 'Ali Veli');
    });

    test('K-4: BulkTextParser flushes previous date before inline date change',
        () {
      const text = '''
HEYBET
04.08.2026 Ali Veli
05.08.2026 Hasan Akbaş
''';
      final result = BulkTextParser.parse(text);
      expect(result.blocks.length, 2);
      expect(result.blocks[0].parsedDate, '2026-08-04');
      expect(
        result.blocks[0].personnelList.map((p) => p.rawName).toList(),
        ['Ali Veli'],
      );
      expect(result.blocks[1].parsedDate, '2026-08-05');
      expect(
        result.blocks[1].personnelList.map((p) => p.rawName).toList(),
        ['Hasan Akbaş'],
      );
    });

    test('K-5: Multi-sheet XLSX escapes XML special characters in sheet names',
        () {
      final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
        days: [
          MultiSheetRosterDay(
            sheetName: 'Nöbet & Hazır Kıta',
            faaliyetAdi: 'NÖBET',
            tarih: '2026-08-05',
            rows: [
              MilitaryRosterRow(
                sNu: 1,
                birligi: '1-B Timi',
                rutbe: 'J.Uzm.Çvş.',
                adSoyad: 'Ali Veli',
                diger: 'NÖBET',
              ),
            ],
          ),
        ],
      );
      final archive = ZipDecoder().decodeBytes(bytes);
      final wb = archive.findFile('xl/workbook.xml');
      expect(wb, isNotNull);
      final xml = utf8.decode(wb!.content as List<int>);
      expect(xml, contains('Nöbet &amp; Hazır Kıta'));
      expect(xml, isNot(contains('Nöbet & Hazır Kıta')));
    });

    test('K-6: SpreadsheetML XML includes ss:Index="3" on merged continuation',
        () {
      final xml = ExcelXmlGenerator.generate(
        faaliyetAdi: 'HEYBET',
        tarih: '2026-08-05',
        rows: [
          MilitaryRosterRow(
            sNu: 1,
            birligi: '1-B Timi',
            rutbe: 'J.Uzm.Çvş.',
            adSoyad: 'Ali Veli',
            diger: 'HEYBET',
          ),
          MilitaryRosterRow(
            sNu: 2,
            birligi: '1-B Timi',
            rutbe: 'J.Uzm.Çvş.',
            adSoyad: 'Hasan Akbaş',
            diger: 'HEYBET',
          ),
        ],
      );
      expect(xml, contains('ss:MergeDown="1"'));
      expect(xml, contains('<Cell ss:Index="3" ss:StyleID="DataCellCenter">'));
    });
  });

  group('Paket 2 & 4: Turkish normalization & edge cases', () {
    test('Y-1: TurkishDateHelper parses uppercase dotted İ months and days',
        () {
      expect(TurkishDateHelper.parseMonthNumber('NİSAN'), 4);
      expect(TurkishDateHelper.parseMonthNumber('NİS'), 4);
      expect(TurkishDateHelper.parseMonthNumber('HAZİRAN'), 6);
      expect(TurkishDateHelper.parseMonthNumber('EKİM'), 10);
      expect(TurkishDateHelper.parseDayOfWeek('PAZARTESİ'), 1);
      expect(TurkishDateHelper.parseDayOfWeek('CUMARTESİ'), 6);
    });

    test('Y-2: DutyAbbreviationMapper handles lowercase Turkish i', () {
      expect(DutyAbbreviationMapper.getAbbreviation('Nöbetçi'), 'Nbt');
      expect(DutyAbbreviationMapper.getAbbreviation('İzinli'), 'İzn');
      expect(DutyAbbreviationMapper.getAbbreviation('Görevli'), 'GÖR');
      expect(DutyAbbreviationMapper.getAbbreviation('İstirahatli'), 'İst');
    });

    test('Y-3 & D-1: MilitaryStructureHelper handles Bölük K.H and 13-B+', () {
      expect(
        MilitaryStructureHelper.getOfficialBirlikName("1'inci Bölük K.H"),
        "1'inci Bl. K.H",
      );
      expect(
        MilitaryStructureHelper.getOfficialBirlikName('nöbet heyeti'),
        'Nöbet Heyeti',
      );
      expect(MilitaryStructureHelper.getBolukName('13-B Timi'), '13-B Timi');
    });

    test('Y-4 & Orta-9: Heybet guard duty and TEMGUNDRAP Turkish matching', () {
      expect(isGuardDuty('Nöbetçi'), isTrue);
      expect(isGuardDuty('nöbetçi'), isTrue);

      final op = TemgundrapActivityConverter.convert(
        activity: const GunlukFaaliyetTableData(
          id: 1,
          faaliyetAdi: 'Asayiş Devriye 25.99 - 26.88',
          tarih: '2026-08-05',
          olusturanKullanici: 'admin',
          olusturmaTarihi: '2026-08-05T08:00:00',
        ),
        assignments: const [],
        personnelMap: const {},
      );
      expect(op.purpose, 'DEVRİYE');
      expect(op.startAt.hour, 8);
      expect(op.endAt.hour, 17);
    });

    test('Orta-10 & D-10: Search punctuation query and empty MatrixDayCell',
        () {
      const sample = [
        PersonelTableData(
          id: 1,
          adSoyad: 'Ahmet Yılmaz',
          rutbe: 'J.Uzm.Çvş.',
          birlik: '1-B Timi',
          aktif: true,
          isDemo: false,
          sortOrder: 0,
          kayitTarihi: '2026-01-01',
        ),
      ];
      expect(PersonnelSearchService.searchPersonnel('---', sample), isEmpty);

      final emptyCell = MatrixDayCell.fromEntries(const []);
      expect(emptyCell.displayCode, '-');
      expect(emptyCell.entries, isEmpty);
    });
  });
}
