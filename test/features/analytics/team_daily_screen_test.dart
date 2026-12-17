import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_filters.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';
import 'package:personelapp2/features/analytics/presentation/team_comparison_tab.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('analytics-settings')));
  await tester.pumpAndSettle();
}

Future<void> closeSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('analytics-settings-close')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('default period includes the first and last day of this month',
      (tester) async {
    AnalyticsFilter? observed;
    await tester.pumpWidget(ProviderScope(overrides: [
      teamAnalyticsProvider.overrideWith((ref, filter) {
        observed = filter;
        return Stream.value(TeamAnalytics(filter: filter, entries: []));
      }),
    ], child: const MaterialApp(home: TeamAnalyticsScreen())));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final format = DateFormat('yyyy-MM-dd');
    expect(observed!.start, format.format(DateTime(now.year, now.month)));
    expect(observed!.end, format.format(DateTime(now.year, now.month + 1, 0)));
    expect(find.byKey(const ValueKey('analytics-kpi-strip')), findsOneWidget);
  });

  testWidgets('explicit day navigates dates and preserves selected filters',
      (tester) async {
    AnalyticsFilter? observed;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await tester.pumpWidget(ProviderScope(
      overrides: [
        teamAnalyticsProvider.overrideWith((ref, filter) {
          observed = filter;
          return Stream.value(TeamAnalytics(
            filter: filter,
            entries: [],
            teams: const {1: '1-B Timi', 2: '2-B Timi'},
          ));
        }),
      ],
      child: MaterialApp(
        home: TeamAnalyticsScreen(
          initialFilter: AnalyticsFilter(start: today, end: today),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(observed!.start, today);
    expect(observed!.end, today);

    await openSettings(tester);
    await tester.tap(find.byKey(const ValueKey('analytics-previous-day')));
    await tester.pumpAndSettle();
    final previous = observed!.start;
    expect(analyticsDate(today).difference(analyticsDate(previous)).inDays, 1);

    tester
        .widget<TeamAnalyticsFilters>(find.byType(TeamAnalyticsFilters))
        .onChanged(AnalyticsFilter(
          start: observed!.start,
          end: observed!.end,
          teamId: 1,
          duty: 'HEYBET',
          status: 'beklemede',
        ));
    await tester.pumpAndSettle();
    await closeSettings(tester);

    // Switching tabs keeps exact filter & date intact without hidden mutations.
    await tester.tap(find.byKey(const ValueKey('tab-matrix')));
    await tester.pumpAndSettle();
    expect(observed!.start, previous);
    expect(observed!.teamId, 1);
    expect(observed!.duty, 'HEYBET');
    expect(observed!.status, 'beklemede');

    await openSettings(tester);
    await tester.tap(find.byKey(const ValueKey('analytics-today')));
    await tester.pumpAndSettle();
    expect(observed!.start, today);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filtered-out teams are excluded from team comparison cards',
      (tester) async {
    final data = TeamAnalytics(
      filter:
          AnalyticsFilter(start: '2026-10-23', end: '2026-10-23', teamId: 1),
      entries: [],
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
    );
    final ledger = PeriodDutyLedger.fromAnalytics(data);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: TeamComparisonTab(ledger: ledger)),
      ),
    ));
    expect(find.text('1-B Timi'), findsOneWidget);
    expect(find.text('2-B Timi'), findsNothing);
  });

  testWidgets(
      'unknown historical teams remain inspectable without current-team inference',
      (tester) async {
    final day = AnalyticsFilter(start: '2026-10-23', end: '2026-10-23');
    final unknown = AnalyticsEntry(
      activityId: 1,
      activityName: 'Faaliyet',
      sourceDate: day.start,
      personnelId: 1,
      personnelName: 'Test Personeli',
      teamId: null,
      teamName: '',
      duty: 'HEYBET',
      status: 'onaylandi',
      coveredDates: [day.start],
    );
    await tester.pumpWidget(ProviderScope(overrides: [
      teamAnalyticsProvider.overrideWith((ref, filter) => Stream.value(
          TeamAnalytics(
              filter: filter, entries: [], unknownEntries: [unknown]))),
    ], child: MaterialApp(home: TeamAnalyticsScreen(initialFilter: day))));
    await tester.pumpAndSettle();
    final notice = find.byKey(const ValueKey('analytics-unknown-teams'));
    await tester.ensureVisible(notice);
    await tester.pumpAndSettle();
    await tester.tap(notice);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Güncel tim bilgisi geçmişe uygulanmaz.'),
      findsOneWidget,
    );
    expect(find.text('Test Personeli'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
