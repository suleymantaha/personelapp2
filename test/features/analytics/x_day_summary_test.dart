import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
import 'package:personelapp2/features/analytics/presentation/team_comparison_tab.dart';
import 'package:personelapp2/features/analytics/presentation/widgets/analytics_kpi_strip.dart';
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

    expect(summary.personnel.first.personnelName, 'Veli Kaya');
    expect(summary.personnel.first.xDays, 25);
    expect(summary.personnel.first.maxConsecutiveXDays, 25);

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
      'V3 KPI strip, team comparison cards, and duty-grouped ribbon render and sort',
      (tester) async {
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      currentHeadcount: 8,
      leaveDaysByPersonnel: const {10: 25},
      entries: [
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
    final ledger = PeriodDutyLedger.fromAnalytics(data);
    final summary = AnalyticsExecutiveSummary.fromLedger(ledger);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            AnalyticsKpiStrip(ledger: ledger),
            TeamComparisonTab(ledger: ledger),
            PersonnelXView(summary: summary),
          ],
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('analytics-kpi-strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('team-compare-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('team-compare-card-2')), findsOneWidget);

    final group1 = find.byKey(const ValueKey('x-group-1'));
    await tester.scrollUntilVisible(
      group1,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(group1);
    await tester.pumpAndSettle();
    await tester.tap(group1);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-ribbon-10')), findsOneWidget);

    final group2 = find.byKey(const ValueKey('x-group-2'));
    await tester.scrollUntilVisible(
      group2,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(group2);
    await tester.pumpAndSettle();
    await tester.tap(group2);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-person-20')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-ribbon-20')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('DutyColorPalette assigns stable colors for every duty and custom names',
      () {
    for (final duty in DutyOrLeaveType.allDuties) {
      final dark = DutyColorPalette.colorFor(duty, isDark: true);
      final light = DutyColorPalette.colorFor(duty, isDark: false);
      expect(dark.a, greaterThan(0.9));
      expect(light.a, greaterThan(0.9));
    }
    expect(
      DutyColorPalette.colorFor('ÖZEL YENİ GÖREV', isDark: true),
      DutyColorPalette.colorFor('özel yeni görev', isDark: true),
    );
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
