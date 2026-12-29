import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/edit_assignment_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_output_group_editor_dialog.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_rank_summary_formatter.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

void main() {
  group('DailyBatchRosterService carryover & sheet name deduplication', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'includes matching previous-day carryover cards when group.includePreviousDayCarryover is true',
      () async {
        final teamId = await db.into(db.timTable).insert(
              TimTableCompanion.insert(
                timAdi: '1-A Timi',
                olusturmaTarihi: '2026-01-01',
              ),
            );
        final p1 = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Ali Kaya',
                rutbe: 'J.Uzm.Çvş.',
                birlik: '1. Bl.',
                timId: Value(teamId),
                kayitTarihi: '2026-01-01',
              ),
            );
        final p2 = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Veli Demir',
                rutbe: 'J.Uzm.Çvş.',
                birlik: '1. Bl.',
                timId: Value(teamId),
                kayitTarihi: '2026-01-01',
              ),
            );

        // Previous day: HAZIR KITA (carryover duty)
        final prevCard = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'HAZIR KITA',
                tarih: '2026-04-09',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-04-09',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: prevCard,
                personelId: p1,
                gorevTimId: Value(teamId),
                gorevVeyaIzin: 'HAZIR KITA',
                durum: 'onaylandi',
              ),
            );

        // Current day: HEYBET
        final curCard = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'HEYBET',
                tarih: '2026-04-10',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-04-10',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: curCard,
                personelId: p2,
                gorevTimId: Value(teamId),
                gorevVeyaIzin: 'HEYBET',
                durum: 'onaylandi',
              ),
            );

        final groupWithCarryover = const DailyOutputGroup(
          id: 'g1',
          name: 'Heybet',
          todayKeywords: ['HEYBET'],
          includePreviousDayCarryover: true,
        );
        final groupWithoutCarryover = const DailyOutputGroup(
          id: 'g2',
          name: 'Heybet No Carry',
          todayKeywords: ['HEYBET'],
          includePreviousDayCarryover: false,
        );

        final plans = await DailyBatchRosterService(db).buildGroupPlans(
          date: '2026-04-10',
          groups: [groupWithCarryover, groupWithoutCarryover],
          carryoverRules: CarryoverDutyPreferences.defaultRules,
        );

        expect(plans[0].selectedCurrentIds, [curCard]);
        expect(plans[0].previousCards.map((c) => c.id), [prevCard]);
        expect(plans[0].selectedPreviousIds, [prevCard]);
        expect(plans[1].selectedPreviousIds, isEmpty);
      },
    );

    test('deduplicates Excel sheet names sharing the same 31-char prefix',
        () async {
      final teamId = await db.into(db.timTable).insert(
            TimTableCompanion.insert(
              timAdi: '1-A Timi',
              olusturmaTarihi: '2026-01-01',
            ),
          );
      final p1 = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Ali Kaya',
              rutbe: 'J.Uzm.Çvş.',
              birlik: '1. Bl.',
              timId: Value(teamId),
              kayitTarihi: '2026-01-01',
            ),
          );
      final card = await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'HEYBET',
              tarih: '2026-04-10',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-04-10',
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: card,
              personelId: p1,
              gorevTimId: Value(teamId),
              gorevVeyaIzin: 'HEYBET',
              durum: 'onaylandi',
            ),
          );

      const prefix = 'Uzun Ortak Grup Basligi OtuzBir';
      final groups = [
        const DailyOutputGroup(
          id: 'g1',
          name: '${prefix}_Birinci',
          todayKeywords: ['HEYBET'],
        ),
        const DailyOutputGroup(
          id: 'g2',
          name: '${prefix}_Ikinci',
          todayKeywords: ['HEYBET'],
        ),
      ];

      final service = DailyBatchRosterService(db);
      final plans = await service.buildGroupPlans(
        date: '2026-04-10',
        groups: groups,
        carryoverRules: const {},
      );
      final file = await service.generateMultiSheetExcel(
        date: '2026-04-10',
        plans: plans,
        signers: heybetRosterSigners,
      );

      expect(file, isNotNull);
      final workbook = Excel.decodeBytes(file!.bytes);
      expect(workbook.tables.keys.length, 2);
    });
  });

  group('ActivityRepository conflict audit & Turkish uppercase safety', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('auditExistingDailyConflicts does not crash on malformed report dates',
        () async {
      final p1 = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Ali Kaya',
              rutbe: 'J.Uzm.Çvş.',
              birlik: '1. Bl.',
              kayitTarihi: '2026-01-01',
            ),
          );
      await db.into(db.raporKayitTable).insert(
            RaporKayitTableCompanion.insert(
              personelId: p1,
              raporBaslangic: 'invalid-date',
              raporBitis: '',
            ),
          );

      final conflicts =
          await ActivityRepository(db).auditExistingDailyConflicts();
      expect(conflicts, isEmpty);
    });

    test('assignOrMoveOnMatrixDate uses Turkish uppercase for new card name',
        () async {
      await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
              kullaniciAdi: 'admin',
              sifre: const Value(''),
              rol: 'yönetici',
            ),
          );
      final p1 = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Ali Kaya',
              rutbe: 'J.Uzm.Çvş.',
              birlik: '1. Bl.',
              kayitTarihi: '2026-01-01',
            ),
          );

      final res = await ActivityRepository(db).assignOrMoveOnMatrixDate(
        personelId: p1,
        targetDate: '2026-04-10',
        duty: 'izinli',
        actor: const UserSessionState(username: 'admin', role: UserRole.admin),
        isOutsideTeam: true,
      );
      final act = await (db.select(db.gunlukFaaliyetTable)
            ..where((t) => t.id.equals(res.activityId)))
          .getSingle();
      expect(act.faaliyetAdi, 'İZİNLİ');
    });
  });

  group('EditAssignmentDialog preserves legacy/unknown duty', () {
    testWidgets('keeps custom duty label instead of overwriting with GÖREVLİ',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      const assignment = FaaliyetPersonelAtamaTableData(
        id: 1,
        faaliyetId: 1,
        personelId: 1,
        gorevVeyaIzin: 'ÖZEL TATBİKAT',
        durum: 'onaylandi',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: EditAssignmentDialog(
                assignment: assignment,
                personnelName: 'Ali Kaya',
                isAdmin: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ÖZEL TATBİKAT'), findsOneWidget);
      expect(find.text('GÖREVLİ'), findsNothing);
    });
  });

  group('formatRankCountLines & Excel summary localization', () {
    test('formats non-zero rank buckets via AppLocalizations and omits zeros',
        () {
      final l10n = lookupAppLocalizations(const Locale('tr'));
      final counts = RankSummaryCounts.calculate(const [
        'J.Yzb.',
        'J.Asb.Çvş.',
        'Uzm.J.',
        'J.Uzm.Çvş.',
        'J.Er',
      ]);
      expect(formatRankCountLines(counts, l10n), [
        l10n.rosterShortRankCountOfficer(1),
        l10n.rosterShortRankCountNco(1),
        l10n.rosterShortRankCountSpecialistGendarmerie(1),
        l10n.rosterShortRankCountSpecialistSergeant(1),
        l10n.rosterShortRankCountEnlisted(1),
      ]);

      final onlyOfficer = RankSummaryCounts.calculate(const ['J.Yzb.']);
      expect(
        formatRankCountLines(onlyOfficer, l10n),
        [l10n.rosterShortRankCountOfficer(1)],
      );
    });

    test('Excel three-box summary uses localized rank count labels', () {
      final l10n = lookupAppLocalizations(const Locale('tr'));
      final bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
        faaliyetAdi: 'HEYBET',
        tarih: '2026-04-10',
        rows: [
          MilitaryRosterRow(
            sNu: 1,
            birligi: '1-A Timi',
            rutbe: 'J.Yzb.',
            adSoyad: 'Ali Kaya',
            diger: '',
            groupCode: 'HAZIR_KITA',
          ),
        ],
      );
      final workbook = Excel.decodeBytes(bytes);
      final texts = workbook.tables.values
          .expand((s) => s.rows)
          .expand((r) => r)
          .map((c) => c?.value?.toString() ?? '')
          .toList();
      expect(texts, contains(l10n.rosterShortRankCountOfficer(1)));
    });
  });

  group('DailyOutputGroupEditorDialog Turkish uppercase keywords', () {
    testWidgets('folds lowercase Turkish i/ı properly when splitting keywords',
        (tester) async {
      DailyOutputGroup? saved;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  saved = await showDialog<DailyOutputGroup>(
                    context: context,
                    builder: (_) => const DailyOutputGroupEditorDialog(),
                  );
                },
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'İzin Grubu');
      await tester.enterText(fields.at(1), 'izinli, istirahat');
      await tester.enterText(fields.at(2), 'ikinci');
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();

      expect(saved, isNotNull);
      expect(saved!.todayKeywords, ['İZİNLİ', 'İSTİRAHAT']);
      expect(saved!.excludeKeywords, ['İKİNCİ']);
    });
  });
}
