import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test(
      'DailyOutputGroupPreferences separates Heybet from Heybet Akşam and persists edits',
      () async {
    const prefs = DailyOutputGroupPreferences();
    final defaults = await prefs.loadGroups();
    expect(defaults.length, 2);

    final heybetGroup = defaults[0];
    final otherGroup = defaults[1];

    expect(
      DailyOutputGroupPreferences.matchesCard(
        cardName: 'Heybet',
        assignmentDuties: const {'HEYBET'},
        group: heybetGroup,
      ),
      isTrue,
    );
    expect(
      DailyOutputGroupPreferences.matchesCard(
        cardName: 'Heybet Akşam',
        assignmentDuties: const {'HEYBET AKŞAM'},
        group: heybetGroup,
      ),
      isFalse,
    );
    expect(
      DailyOutputGroupPreferences.matchesCard(
        cardName: 'Heybet Akşam',
        assignmentDuties: const {'HEYBET AKŞAM'},
        group: otherGroup,
      ),
      isTrue,
    );
    expect(
      DailyOutputGroupPreferences.matchesCard(
        cardName: 'Gülüşkür',
        assignmentDuties: const {'GÜLÜŞKÜR'},
        group: otherGroup,
      ),
      isTrue,
    );

    final custom = [
      ...defaults,
      const DailyOutputGroup(
        id: 'kule',
        name: 'Hafta Sonu Kule',
        todayKeywords: ['KULE'],
        includePreviousDayCarryover: false,
      ),
    ];
    await prefs.saveGroups(custom);
    final loaded = await prefs.loadGroups();
    expect(loaded.length, 3);
    expect(loaded.last.name, 'Hafta Sonu Kule');

    final reset = await prefs.resetToDefaults();
    expect(reset.length, 2);
  });

  test(
      'DailyBatchRosterService splits Heybet and combined duties into multi-sheet Excel and separate files',
      () async {
    final p1 = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Ali Yılmaz',
            rutbe: 'J.Asb.Çvş.',
            birlik: '1. Tim',
            kayitTarihi: '2026-01-01',
          ),
        );
    final p2 = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Veli Kaya',
            rutbe: 'J.Uzm.Çvş.',
            birlik: '1. Tim',
            kayitTarihi: '2026-01-01',
          ),
        );
    final p3 = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Mehmet Demir',
            rutbe: 'J.Uzm.Çvş.',
            birlik: '1. Tim',
            kayitTarihi: '2026-01-01',
          ),
        );

    final prevCarry = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Hazır Kıta',
            tarih: '2026-12-15',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-15',
          ),
        );
    final todayHeybet = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Heybet',
            tarih: '2026-12-16',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-16',
          ),
        );
    final todayHeybetAksam = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Heybet Akşam',
            tarih: '2026-12-16',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-16',
          ),
        );
    final todayNobet = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Nöbet',
            tarih: '2026-12-16',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-16',
          ),
        );

    Future<void> assign(int faaliyetId, int personelId, String duty) =>
        db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: faaliyetId,
                personelId: personelId,
                gorevVeyaIzin: duty,
                durum: 'onaylandi',
              ),
            );

    await assign(prevCarry, p3, 'HAZIR KITA');
    await assign(todayHeybet, p1, 'HEYBET');
    await assign(todayHeybetAksam, p2, 'HEYBET AKŞAM');
    await assign(todayNobet, p2, 'NÖBET');

    final service = DailyBatchRosterService(db);
    final plans = await service.buildGroupPlans(
      date: '2026-12-16',
      groups: DailyOutputGroupPreferences.defaultGroups,
      carryoverRules: CarryoverDutyPreferences.defaultRules,
    );

    expect(plans.length, 2);
    // Group 1: Heybet only (no Heybet Akşam, no previous day carryover)
    expect(plans[0].selectedCurrentIds, [todayHeybet]);
    expect(plans[0].selectedPreviousIds, isEmpty);
    expect(plans[0].uniqueSelectedPeople, {p1});

    // Group 2: Today's Nöbet + Heybet Akşam (daily archive default has no carryover)
    expect(plans[1].selectedCurrentIds, [todayHeybetAksam, todayNobet]);
    expect(plans[1].selectedPreviousIds, isEmpty);
    expect(plans[1].uniqueSelectedPeople, {p2});

    // Multi-sheet Excel
    final workbook = await service.generateMultiSheetExcel(
      date: '2026-12-16',
      plans: plans,
      signers: heybetRosterSigners,
    );
    expect(workbook, isNotNull);
    expect(workbook!.fileName, '2026-12-16_Gunluk_Faaliyet_Ciktilari.xlsx');
    final decoded = Excel.decodeBytes(workbook.bytes);
    expect(decoded.tables.keys.length, 2);
    expect(decoded.tables.keys.first, 'Heybet');

    // Separate Excel files (archive format keeps each approved assignment row)
    final sepExcel = await service.generateSeparateFiles(
      date: '2026-12-16',
      plans: plans,
      format: MonthlyBatchExportFormat.excel,
      signers: heybetRosterSigners,
    );
    expect(sepExcel.files.length, 2);
    expect(sepExcel.files[0].rowCount, 1);
    expect(sepExcel.files[1].rowCount, 2);

    // Multi-day date range (2026-12-15 .. 2026-12-16)
    final rangePlans = await service.buildRangeGroupPlans(
      startDate: '2026-12-15',
      endDate: '2026-12-16',
      groups: DailyOutputGroupPreferences.defaultGroups,
      carryoverRules: CarryoverDutyPreferences.defaultRules,
    );
    expect(rangePlans.length, 2);
    expect(rangePlans[0].activeDayCount, 1); // Heybet only on Dec 16
    expect(rangePlans[1].activeDayCount, 2); // Hazır Kıta (Dec 15) + Nöbet/Heybet Akşam (Dec 16)

    final rangeWorkbooks = await service.generateRangeMultiSheetWorkbooks(
      rangePlans: rangePlans,
      signers: heybetRosterSigners,
    );
    expect(rangeWorkbooks.length, 2);
    final heybetBook = Excel.decodeBytes(rangeWorkbooks[0].bytes);
    expect(heybetBook.tables.keys.toList(), ['16']);
    final otherBook = Excel.decodeBytes(rangeWorkbooks[1].bytes);
    expect(otherBook.tables.keys.toList(), ['15', '16']);

    final rangeSeparate = await service.generateRangeSeparateFiles(
      rangePlans: rangePlans,
      format: MonthlyBatchExportFormat.excel,
      signers: heybetRosterSigners,
    );
    expect(rangeSeparate.files.length, 3);
  });

  test(
      'DailyBatchRosterService Excel matches archive format: merges Birlik/Diger, omits signatures, includes summary',
      () async {
    Future<int> addPerson(String name, String rank) =>
        db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: name,
                rutbe: rank,
                birlik: '3. Bl.',
                kayitTarihi: '2026-01-01',
              ),
            );

    final p1 = await addPerson('Ali Bir', 'J.Ütğm.');
    final p2 = await addPerson('Veli İki', 'J.Uzm.Çvş.');
    final p3 = await addPerson('Can Üç', 'J.Asb.Üçvş.');
    final p4 = await addPerson('Ege Dört', 'J.Uzm.Çvş.');

    final hkCard = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Hazır Kıta',
            tarih: '2026-12-17',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-17',
          ),
        );
    final gulCard = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Gülüşkür',
            tarih: '2026-12-17',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-17',
          ),
        );

    Future<void> assign(int cardId, int pid, String duty) =>
        db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: cardId,
                personelId: pid,
                gorevVeyaIzin: duty,
                durum: 'onaylandi',
              ),
            );

    await assign(hkCard, p1, 'HAZIR KITA');
    await assign(hkCard, p2, 'HAZIR KITA');
    await assign(gulCard, p3, 'GÜLÜŞKÜR');
    await assign(gulCard, p4, 'GÜLÜŞKÜR');

    final service = DailyBatchRosterService(db);
    final plans = await service.buildGroupPlans(
      date: '2026-12-17',
      groups: DailyOutputGroupPreferences.defaultGroups,
      carryoverRules: const {},
    );

    void verifyArchiveExcelBytes(List<int> bytes) {
      final zip = ZipDecoder().decodeBytes(bytes);
      final sheetXml = utf8.decode(
        zip.findFile('xl/worksheets/sheet1.xml')!.content as List<int>,
      );
      final sharedXml = zip.findFile('xl/sharedStrings.xml') == null
          ? ''
          : utf8.decode(
              zip.findFile('xl/sharedStrings.xml')!.content as List<int>,
            );
      final combinedText = '$sheetXml\n$sharedXml';

      // Vertical merges for BİRLİĞİ (B3:B4, B5:B6) and DİĞER (G3:G4, G5:G6)
      expect(sheetXml, contains('ref="B3:B4"'));
      expect(sheetXml, contains('ref="G3:G4"'));
      expect(sheetXml, contains('ref="B5:B6"'));
      expect(sheetXml, contains('ref="G5:G6"'));
      // No signature block (Tanzim Eden / Tasdik Eden)
      expect(combinedText.toUpperCase(), isNot(contains('TANZİM EDEN')));
      expect(combinedText.toUpperCase(), isNot(contains('TASDİK EDEN')));
      // Archive summary box present
      expect(combinedText, contains('Hazır Kıta'));
      expect(combinedText, contains('Gülüşkür'));
    }

    final multi = await service.generateMultiSheetExcel(
      date: '2026-12-17',
      plans: plans,
      signers: heybetRosterSigners,
    );
    expect(multi, isNotNull);
    verifyArchiveExcelBytes(multi!.bytes);

    final sep = await service.generateSeparateFiles(
      date: '2026-12-17',
      plans: plans,
      format: MonthlyBatchExportFormat.excel,
      signers: heybetRosterSigners,
    );
    expect(sep.files.length, 1);
    verifyArchiveExcelBytes(sep.files.single.bytes);
  });
}
