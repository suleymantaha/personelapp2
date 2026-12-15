import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/analytics_balance_hero.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
import 'package:personelapp2/features/analytics/presentation/team_load_range_card.dart';
import 'package:personelapp2/features/analytics/services/monthly_analytics_pdf_exporter.dart';

void main() {
  final period = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');

  AnalyticsEntry entry({
    required int activityId,
    required int personId,
    required String personName,
    required int teamId,
    required String teamName,
    required String duty,
    required String sourceDate,
    required List<String> coveredDates,
  }) =>
      AnalyticsEntry(
        activityId: activityId,
        activityName: 'Faaliyet #$activityId',
        sourceDate: sourceDate,
        personnelId: personId,
        personnelName: personName,
        teamId: teamId,
        teamName: teamName,
        duty: duty,
        status: 'onaylandi',
        coveredDates: coveredDates,
      );

  test(
      'computes net X days, leave-adjusted effective rate, streaks, and balance score',
      () {
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      currentHeadcount: 10,
      leaveDaysByPersonnel: const {10: 15},
      entries: [
        // Ali: same day (Oct 2) two different duties => 1 net X day, 2 tasks.
        entry(
          activityId: 1,
          personId: 10,
          personName: 'Ali Yılmaz',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'METİ',
          sourceDate: '2026-10-02',
          coveredDates: const ['2026-10-02'],
        ),
        entry(
          activityId: 2,
          personId: 10,
          personName: 'Ali Yılmaz',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'HEYBET',
          sourceDate: '2026-10-02',
          coveredDates: const ['2026-10-02'],
        ),
        // Ali: 2-day duty spanning Oct 5-6 => +2 net X days (total 3 X).
        entry(
          activityId: 3,
          personId: 10,
          personName: 'Ali Yılmaz',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'HAZIR KITA',
          sourceDate: '2026-10-05',
          coveredDates: const ['2026-10-05', '2026-10-06'],
        ),
        // Veli: 25 consecutive X days (no artificial cap).
        for (var day = 1; day <= 25; day++)
          entry(
            activityId: 100 + day,
            personId: 20,
            personName: 'Veli Kaya',
            teamId: 2,
            teamName: '2-B Timi',
            duty: 'METİ',
            sourceDate: '2026-10-${day.toString().padLeft(2, '0')}',
            coveredDates: ['2026-10-${day.toString().padLeft(2, '0')}'],
          ),
      ],
    );

    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);
    expect(summary.totalXDays, 28);
    expect(summary.uniquePersonnel, 2);
    expect(summary.totalTasks, 28);
    expect(summary.recordedDays, 25);
    expect(summary.topDuty, 'METİ');
    expect(summary.balanceScore, inInclusiveRange(0, 100));
    expect(summary.insights, isNotEmpty);

    // Veli: 25 consecutive days.
    expect(summary.personnel.first.personnelName, 'Veli Kaya');
    expect(summary.personnel.first.xDays, 25);
    expect(summary.personnel.first.maxConsecutiveXDays, 25);

    // Ali: 3 X days, 15 leave days => availableDays = 16, effectiveRate = 3/16.
    final ali = summary.personnel.last;
    expect(ali.personnelName, 'Ali Yılmaz');
    expect(ali.xDays, 3);
    expect(ali.leaveDays, 15);
    expect(ali.availableDays, 16);
    expect(ali.effectiveRate, closeTo(3 / 16, 0.001));
    expect(ali.maxConsecutiveXDays, 2);

    final team1 = summary.teamById(1)!;
    expect(team1.minX, 3);
    expect(team1.maxX, 3);
    expect(team1.leaveDays, 15);

    final team2 = summary.teamById(2)!;
    expect(team2.totalXDays, 25);
    expect(team2.averageXPerPerson, 25.0);
  });

  testWidgets(
      'V2 cockpit hero, team range card, and duty-grouped ribbon render and sort',
      (tester) async {
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      currentHeadcount: 8,
      leaveDaysByPersonnel: const {10: 25},
      entries: [
        // Zeynep: 4 X days + 25 leave days => available 6 => 67% effective
        for (var day = 1; day <= 4; day++)
          entry(
            activityId: day,
            personId: 10,
            personName: 'Zeynep',
            teamId: 1,
            teamName: '1-B Timi',
            duty: 'METİ',
            sourceDate: '2026-10-0$day',
            coveredDates: ['2026-10-0$day'],
          ),
        // Ahmet: 6 X days (0 leave) => available 31 => 19% effective
        for (var day = 1; day <= 3; day++)
          entry(
            activityId: 50 + day,
            personId: 20,
            personName: 'Ahmet',
            teamId: 2,
            teamName: '2-B Timi',
            duty: 'HAZIR KITA',
            sourceDate: '2026-10-${(day * 2 - 1).toString().padLeft(2, '0')}',
            coveredDates: [
              '2026-10-${(day * 2 - 1).toString().padLeft(2, '0')}',
              '2026-10-${(day * 2).toString().padLeft(2, '0')}',
            ],
          ),
      ],
    );
    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            AnalyticsBalanceHero(summary: summary),
            TeamLoadRangeCard(summary: summary),
            PersonnelXView(summary: summary),
          ],
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('analytics-balance-hero')), findsOneWidget);
    expect(find.byKey(const ValueKey('team-load-range-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-group-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-group-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-person-10')), findsNothing);
    expect(find.text('10 X'), findsOneWidget);

    // Expand 1-B Timi group card to reveal Zeynep and her ribbon.
    final group1 = find.byKey(const ValueKey('x-group-1'));
    await tester.ensureVisible(group1);
    await tester.pumpAndSettle();
    await tester.tap(group1);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-ribbon-10')), findsOneWidget);

    // Switch to flat list mode to verify cross-team sorting.
    final flatMode = find.byKey(const ValueKey('x-mode-flat'));
    await tester.ensureVisible(flatMode);
    await tester.pumpAndSettle();
    await tester.tap(flatMode);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-ribbon-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-ribbon-20')), findsOneWidget);

    // Default sort: most X first -> Ahmet (6 X) above Zeynep (4 X).
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-person-20'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-person-10'))).dy),
    );

    // Sort by effective rate -> Zeynep (67%) above Ahmet (19%).
    final sortEffective = find.byKey(const ValueKey('x-sort-effective'));
    await tester.ensureVisible(sortEffective);
    await tester.pumpAndSettle();
    await tester.tap(sortEffective);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-person-10'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-person-20'))).dy),
    );
    expect(tester.takeException(), isNull);
  });

  test('16:9 landscape PDF briefing exporter produces valid PDF bytes',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi'},
      leaveDaysByPersonnel: const {10: 5},
      entries: [
        entry(
          activityId: 1,
          personId: 10,
          personName: 'Ali Yılmaz',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'METİ',
          sourceDate: '2026-10-02',
          coveredDates: const ['2026-10-02'],
        ),
      ],
    );
    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);
    final bytes = await MonthlyAnalyticsPdfExporter.generate(
      data: data,
      summary: summary,
      generatedAt: DateTime(2026, 10, 31, 18, 0),
    );
    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });
}
