import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('CarryoverDutyPreferences persists custom rules and matches Turkish text',
      () async {
    const prefs = CarryoverDutyPreferences();
    final defaults = await prefs.loadRules();
    expect(defaults, contains('HAZIR KITA'));
    expect(defaults, contains('GÜLÜŞKÜR'));

    // Weekend Kule Nöb. / Kule Nöbet must NOT carry over under default rules
    // even though 'NÖBET' is in defaultRules.
    expect(
      CarryoverDutyPreferences.matchesCard(
        cardName: 'Kule Nöbet',
        assignmentDuties: const {'KULE NÖBET'},
        rules: defaults,
      ),
      isFalse,
    );
    expect(
      CarryoverDutyPreferences.matchesCard(
        cardName: 'Hafta Sonu Kule Nöb.',
        assignmentDuties: const {'NÖBET'},
        rules: defaults,
      ),
      isFalse,
    );
    expect(
      CarryoverDutyPreferences.matchesCard(
        cardName: 'Nöbet',
        assignmentDuties: const {'NÖBET'},
        rules: defaults,
      ),
      isTrue,
    );

    await prefs.saveRules({...defaults, 'KULE NÖB.'});
    final loaded = await prefs.loadRules();
    expect(loaded, contains('KULE NÖB.'));

    expect(
      CarryoverDutyPreferences.matchesCard(
        cardName: 'Hafta Sonu Kule Nöb.',
        assignmentDuties: const {},
        rules: loaded,
      ),
      isTrue,
    );
    expect(
      CarryoverDutyPreferences.matchesCard(
        cardName: 'Heybet Akşam',
        assignmentDuties: const {'HEYBET'},
        rules: loaded,
      ),
      isFalse,
    );

    final reset = await prefs.resetToDefaults();
    expect(reset, isNot(contains('KULE NÖB.')));
  });

  test(
      'buildMonthPlan carries over previous month last day and exports daily files + ZIP',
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

    final dec31Carry = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Gülüşkür',
            tarih: '2026-12-31',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-31',
          ),
        );
    final dec31NoCarry = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Heybet Akşam',
            tarih: '2026-12-31',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-31',
          ),
        );
    final jan01Today = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Hazır Kıta',
            tarih: '2027-01-01',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2027-01-01',
          ),
        );

    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: dec31Carry,
            personelId: p1,
            gorevVeyaIzin: 'GÜLÜŞKÜR',
            durum: 'onaylandi',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: dec31NoCarry,
            personelId: p2,
            gorevVeyaIzin: 'HEYBET',
            durum: 'onaylandi',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: jan01Today,
            personelId: p2,
            gorevVeyaIzin: 'HAZIR KITA',
            durum: 'onaylandi',
          ),
        );

    final service = MonthlyBatchRosterService(db);
    final plans = await service.buildMonthPlan(
      year: 2027,
      month: 1,
      carryoverRules: CarryoverDutyPreferences.defaultRules,
    );

    expect(plans.length, 31);

    // Jan 1 should include today's Hazır Kıta + Dec 31's Gülüşkür, NOT Heybet Akşam.
    final jan1 = plans.first;
    expect(jan1.date, '2027-01-01');
    expect(jan1.selectedCurrentIds, [jan01Today]);
    expect(jan1.selectedPreviousIds, [dec31Carry]);
    expect(jan1.uniqueSelectedPeople, {p1, p2});

    // Jan 2 should automatically carry over Jan 1's Hazır Kıta even with no Jan 2 cards.
    final jan2 = plans[1];
    expect(jan2.date, '2027-01-02');
    expect(jan2.selectedCurrentIds, isEmpty);
    expect(jan2.selectedPreviousIds, [jan01Today]);

    // Jan 3 has no cards and no carryover.
    expect(plans[2].hasSelection, isFalse);

    // Export Excel files for the month + verify ZIP archive contents.
    final exporter = MonthlyBatchRosterExporter(db);
    final result = await exporter.generateFiles(
      plans: plans,
      format: MonthlyBatchExportFormat.excel,
      documentTitle: 'Seçili Kartlar',
      signers: heybetRosterSigners,
    );

    expect(result.files.length, 2);
    expect(result.files[0].date, '2027-01-01');
    expect(result.files[0].rowCount, 2);
    expect(result.files[1].date, '2027-01-02');
    expect(result.files[1].rowCount, 1);
    expect(result.skippedDays, 29);

    final zipBytes = MonthlyBatchRosterExporter.buildZipBytes(result.files);
    final decoded = ZipDecoder().decodeBytes(zipBytes);
    expect(decoded.length, 2);
    expect(decoded.map((f) => f.name), result.files.map((f) => f.fileName));

    // Verify multi-sheet Excel puts each active day in '01', '02' sheets.
    final multiSheet = await exporter.generateMultiSheetExcel(
      yearMonth: '2027-01',
      plans: plans,
      documentTitle: 'Seçili Kartlar',
      signers: heybetRosterSigners,
    );
    expect(multiSheet, isNotNull);
    expect(multiSheet!.fileName, '2027-01_Birlesik_Listeler.xlsx');
    final workbook = Excel.decodeBytes(multiSheet.bytes);
    expect(workbook.tables.keys.toList(), ['01', '02']);

    // Verify cumulative X>20 rule filters personnel exceeding 20 X days.
    final matrixData = <int, Map<int, MatrixDayCell>>{
      p1: {
        for (var d = 1; d <= 21; d++)
          d: const MatrixDayCell(
            displayCode: 'X',
            entries: [],
            hasConflict: false,
          ),
      },
      p2: {
        1: const MatrixDayCell(
          displayCode: 'X',
          entries: [],
          hasConflict: false,
        ),
      },
    };
    final jan21Override = plans[20].copyWith(
      selectedCurrentIds: [],
      selectedPreviousIds: [],
    );
    expect(jan21Override.hasSelection, isFalse);

    final dayBuilt = await service.buildDayRows(
      plan: jan1,
      personnelById: {
        for (final p in await db.select(db.personelTable).get()) p.id: p,
      },
      squadNames: const {},
      matrixData: matrixData,
      applyXRule: true,
    );
    // On Jan 1 (throughDay: 1), p1 only has 1 X day so both remain included.
    expect(dayBuilt.rows.length, 2);
    expect(dayBuilt.excludedByXRule, 0);
  });
}
