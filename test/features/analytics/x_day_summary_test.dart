import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/analytics_executive_strip.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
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

  test('computes net X days, deduplicating same-day duties and counting 2-day coverage', () {
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      currentHeadcount: 10,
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
        // Veli: 25 X days in the month (no artificial cap).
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

    // Ordered by highest X days first: Veli (25) then Ali (3).
    expect(summary.personnel.first.personnelName, 'Veli Kaya');
    expect(summary.personnel.first.xDays, 25);
    expect(summary.personnel.last.personnelName, 'Ali Yılmaz');
    expect(summary.personnel.last.xDays, 3);
    expect(summary.personnel.last.taskCount, 3);

    final team1 = summary.teamById(1)!;
    expect(team1.totalXDays, 3);
    expect(team1.taskCount, 3);
    expect(team1.averageXPerPerson, 3.0);

    final team2 = summary.teamById(2)!;
    expect(team2.totalXDays, 25);
    expect(team2.averageXPerPerson, 25.0);
  });

  testWidgets('executive strip and personnel X view render and sort cleanly',
      (tester) async {
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      currentHeadcount: 8,
      entries: [
        entry(
          activityId: 1,
          personId: 10,
          personName: 'Zeynep',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'METİ',
          sourceDate: '2026-10-02',
          coveredDates: const ['2026-10-02'],
        ),
        entry(
          activityId: 2,
          personId: 20,
          personName: 'Ahmet',
          teamId: 2,
          teamName: '2-B Timi',
          duty: 'HAZIR KITA',
          sourceDate: '2026-10-05',
          coveredDates: const ['2026-10-05', '2026-10-06'],
        ),
      ],
    );
    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            AnalyticsExecutiveStrip(summary: summary),
            PersonnelXView(summary: summary),
          ],
        ),
      ),
    ));

    expect(find.text('3 X'), findsOneWidget);
    expect(find.text('2 görev'), findsOneWidget);
    expect(find.text('2 tim'), findsOneWidget);
    expect(find.text('Ahmet'), findsOneWidget);
    expect(find.text('Zeynep'), findsOneWidget);

    // Default sort: most X first -> Ahmet (2 X) above Zeynep (1 X).
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-person-20'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-person-10'))).dy),
    );

    // Switch to least X -> Zeynep above Ahmet.
    await tester.tap(find.byKey(const ValueKey('x-sort-asc')));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-person-10'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-person-20'))).dy),
    );
    expect(tester.takeException(), isNull);
  });

  test('PDF summary exporter produces valid PDF bytes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = TeamAnalytics(
      filter: period,
      teams: const {1: '1-B Timi'},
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
