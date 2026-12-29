import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/analytics/data/team_analytics_repository.dart';
import 'package:personelapp2/features/analytics/domain/analytics_command_cockpit.dart';
import 'package:personelapp2/features/analytics/domain/analytics_duty_resolver.dart';
import 'package:personelapp2/features/analytics/domain/monthly_analytics_report.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';
import 'package:personelapp2/features/analytics/presentation/team_duty_matrix_tab.dart';
import 'package:personelapp2/features/analytics/services/monthly_analytics_excel_exporter.dart';

void main() {
  final oct = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');

  test('MonthlyAnalyticsReport + Excel respects DutyScaleFilter', () {
    final roster = [
      for (var i = 1; i <= 3; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: 'Üye $i',
          rank: 'J.Uzm.Çvş.',
          teamId: 1,
          teamName: '1. Tim',
        ),
    ];
    final entries = [
      // Team-scale occurrence (3 people) on Oct 2
      for (var i = 1; i <= 3; i++)
        AnalyticsEntry(
          activityId: 10,
          activityName: 'Heybet',
          sourceDate: '2026-10-02',
          personnelId: i,
          personnelName: 'Üye $i',
          teamId: 1,
          teamName: '1. Tim',
          duty: 'HEYBET',
          status: 'onaylandi',
          coveredDates: const ['2026-10-02'],
        ),
      // Individual-scale occurrence (1 person) on Oct 3
      AnalyticsEntry(
        activityId: 11,
        activityName: 'Kule',
        sourceDate: '2026-10-03',
        personnelId: 1,
        personnelName: 'Üye 1',
        teamId: 1,
        teamName: '1. Tim',
        duty: 'KULE NÖB.',
        status: 'onaylandi',
        coveredDates: const ['2026-10-03'],
      ),
    ];
    final data = TeamAnalytics(
      filter: oct,
      teams: const {1: '1. Tim'},
      rosterPersonnel: roster,
      entries: entries,
    );

    final teamOnlyReport = MonthlyAnalyticsReport(
      data: data,
      asOf: DateTime(2026, 10, 15),
      scaleFilter: DutyScaleFilter.teamOnly,
    );
    final book = Excel.decodeBytes(
      MonthlyAnalyticsExcelExporter.generate(teamOnlyReport),
    );
    // Person 1 should have 1 X (teamOnly), NOT 2 X (all)
    final sheet = book['Personel X'];
    int? person1X;
    for (var r = 1; r < sheet.maxRows; r++) {
      final name = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r)).value;
      if (name == TextCellValue('Üye 1')) {
        person1X = (sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: r)).value as IntCellValue).value;
      }
    }
    expect(person1X, 1);
  });

  test('AnalyticsCommandCockpit captures Tim Dışı X-days for squad-assigned personnel', () {
    final data = TeamAnalytics(
      filter: oct,
      teams: const {1: '1. Tim'},
      rosterPersonnel: const [
        AnalyticsRosterPerson(
          personnelId: 1,
          personnelName: 'Ahmet KILIÇ',
          rank: 'J.Ütğm.',
          teamId: 1,
          teamName: '1. Tim',
        ),
      ],
      entries: [
        AnalyticsEntry(
          activityId: 50,
          activityName: 'Nöbetçi Subay',
          sourceDate: '2026-10-05',
          personnelId: 1,
          personnelName: 'Ahmet KILIÇ',
          teamId: null,
          teamName: 'Tim dışı',
          duty: 'NÖB. SB.',
          status: 'onaylandi',
          coveredDates: const ['2026-10-05', '2026-10-06'],
        ),
      ],
    );

    final ledger = PeriodDutyLedger.fromAnalytics(data);
    final cockpit = AnalyticsCommandCockpit.fromLedger(ledger, referenceDate: '2026-10-10');

    expect(cockpit.outsideTeam, isNotNull);
    expect(cockpit.outsideTeam!.totalXDays, 2);
    expect(cockpit.outsideTeam!.personnelCount, 1);
  });

  testWidgets('TeamDutyMatrixTab deduplicates same-day outside-team duties per person-day', (tester) async {
    final data = TeamAnalytics(
      filter: oct,
      teams: const {1: '1. Tim'},
      rosterPersonnel: const [
        AnalyticsRosterPerson(
          personnelId: 99,
          personnelName: 'Karargah Subay',
          rank: 'J.Ütğm.',
          teamId: null,
          teamName: 'Tim dışı',
        ),
      ],
      entries: [
        // Two different activities on the SAME day for the SAME duty & person
        AnalyticsEntry(
          activityId: 61,
          activityName: 'Nöb 1',
          sourceDate: '2026-10-05',
          personnelId: 99,
          personnelName: 'Karargah Subay',
          teamId: null,
          teamName: 'Tim dışı',
          duty: 'HEYBET',
          status: 'onaylandi',
          coveredDates: const ['2026-10-05'],
        ),
        AnalyticsEntry(
          activityId: 62,
          activityName: 'Nöb 2',
          sourceDate: '2026-10-05',
          personnelId: 99,
          personnelName: 'Karargah Subay',
          teamId: null,
          teamName: 'Tim dışı',
          duty: 'HEYBET',
          status: 'onaylandi',
          coveredDates: const ['2026-10-05'],
        ),
      ],
    );
    final ledger = PeriodDutyLedger.fromAnalytics(data);
    final cockpit = AnalyticsCommandCockpit.fromLedger(ledger, referenceDate: '2026-10-10');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TeamDutyMatrixTab(ledger: ledger, cockpit: cockpit),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Outside-team HEYBET cell must show 1 X (deduped), not 2 X
    expect(find.text('2 X'), findsNothing);
    expect(find.text('1 X'), findsWidgets);
  });

  test('TeamAnalyticsRepository preserves medical leave days for historically transferred personnel', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final team1 = await db.into(db.timTable).insert(
      TimTableCompanion.insert(timAdi: '1. Tim', olusturmaTarihi: '2026-01-01'),
    );
    final team2 = await db.into(db.timTable).insert(
      TimTableCompanion.insert(timAdi: '2. Tim', olusturmaTarihi: '2026-01-01'),
    );
    // Currently in team2, but during October was in team1 via tim_uyelik_gecmisi_table
    final personId = await db.into(db.personelTable).insert(
      PersonelTableCompanion.insert(
        adSoyad: 'Transferred Person',
        rutbe: 'J.Uzm.Çvş.',
        birlik: 'Test',
        timId: Value(team2),
        kayitTarihi: '2026-01-01',
      ),
    );
    await db.into(db.timUyelikGecmisiTable).insert(
      TimUyelikGecmisiTableCompanion.insert(
        personelId: personId,
        timId: Value(team1),
        tarih: '2026-01-01',
        islem: 'eklendi',
      ),
    );
    await db.into(db.timUyelikGecmisiTable).insert(
      TimUyelikGecmisiTableCompanion.insert(
        personelId: personId,
        timId: Value(team2),
        tarih: '2026-11-01',
        islem: 'eklendi',
      ),
    );
    await db.into(db.raporKayitTable).insert(
      RaporKayitTableCompanion.insert(
        personelId: personId,
        raporBaslangic: '2026-10-10',
        raporBitis: '2026-10-12',
        aciklama: const Value('İstirahat'),
      ),
    );

    final result = await TeamAnalyticsRepository(db).load(
      AnalyticsFilter(start: '2026-10-01', end: '2026-10-31', teamId: team1),
      const UserSessionState(username: 'admin', role: UserRole.admin),
    );

    expect(result.rosterPersonnel.map((p) => p.personnelId), contains(personId));
    expect(result.leaveDaysByPersonnel[personId], 3);
  });

  test('AnalyticsDutyResolver matches Turkish lowercase dotless ı names', () {
    final resolver = AnalyticsDutyResolver(const ['AHMET KILIÇ']);
    expect(
      resolver.resolve(duty: 'J.Er Ahmet Kılıç', activityName: 'HEYBET'),
      'HEYBET',
    );
  });

  testWidgets('PersonnelWorkloadTab filters byTeam grouped view with Turkish ı and warnings pill resets mode on tab 2', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fixture = TeamAnalytics(
      filter: oct,
      teams: const {1: '1. Tim'},
      rosterPersonnel: const [
        AnalyticsRosterPerson(
          personnelId: 1,
          personnelName: 'AHMET KILIÇ',
          rank: 'J.Uzm.Çvş.',
          teamId: 1,
          teamName: '1. Tim',
        ),
        AnalyticsRosterPerson(
          personnelId: 2,
          personnelName: 'MEHMET DEMİR',
          rank: 'J.Uzm.Çvş.',
          teamId: 1,
          teamName: '1. Tim',
        ),
      ],
      entries: [
        for (var d = 1; d <= 19; d++)
          AnalyticsEntry(
            activityId: 100 + d,
            activityName: 'Heybet',
            sourceDate: '2026-10-${d.toString().padLeft(2, '0')}',
            personnelId: 1,
            personnelName: 'AHMET KILIÇ',
            teamId: 1,
            teamName: '1. Tim',
            duty: 'HEYBET',
            status: 'onaylandi',
            coveredDates: ['2026-10-${d.toString().padLeft(2, '0')}'],
          ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamAnalyticsProvider.overrideWith((ref, filter) => Stream.value(fixture)),
        ],
        child: MaterialApp(home: TeamAnalyticsScreen(initialFilter: oct, initialTab: 2)),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Search Turkish lowercase 'kılıç' in flat mode
    await tester.enterText(find.byKey(const ValueKey('person-workload-search')), 'kılıç');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-person-2')), findsNothing);

    // 2. Switch to byTeam grouped mode — search must still filter!
    final groupedChip = find.byKey(const ValueKey('person-filter-grouped'));
    await tester.ensureVisible(groupedChip);
    await tester.pumpAndSettle();
    await tester.tap(groupedChip);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. Tim'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-person-2')), findsNothing);

    // Clear search and test warnings pill re-click while already on tab 2
    await tester.enterText(find.byKey(const ValueKey('person-workload-search')), '');
    await tester.pumpAndSettle();

    // Trigger warnings -> sets near20X
    await tester.tap(find.byKey(const ValueKey('analytics-insights-strip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('analytics-warnings-inspect-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-2')), findsNothing);

    // Switch manually to highLoad (both visible)
    final highChip = find.byKey(const ValueKey('person-filter-high'));
    await tester.ensureVisible(highChip);
    await tester.pumpAndSettle();
    await tester.tap(highChip);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-2')), findsOneWidget);

    // Click warnings pill again while still on tab 2 -> must jump back to near20X!
    await tester.tap(find.byKey(const ValueKey('analytics-insights-strip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('analytics-warnings-inspect-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-2')), findsNothing);
  });
}
