import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';

void main() {
  final october = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');

  TeamAnalytics buildSampleData(AnalyticsFilter filter) {
    final roster = [
      for (var i = 1; i <= 4; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: '1B Personel $i',
          rank: 'Er',
          teamId: 1,
          teamName: '1-B Timi',
        ),
      const AnalyticsRosterPerson(
        personnelId: 50,
        personnelName: '2B Sıfır Görevli',
        rank: 'Onb.',
        teamId: 2,
        teamName: '2-B Timi',
      ),
    ];

    final allEntries = <AnalyticsEntry>[
      for (var day = 2; day <= 5; day++)
        for (var pid = 1; pid <= 3; pid++)
          AnalyticsEntry(
            activityId: 100 + day,
            activityName: 'Gülüşkür Operasyonu',
            sourceDate: '2026-10-0$day',
            personnelId: pid,
            personnelName: '1B Personel $pid',
            teamId: 1,
            teamName: '1-B Timi',
            duty: 'GÜLÜŞKÜR',
            status: 'onaylandi',
            coveredDates: ['2026-10-0$day'],
          ),
      AnalyticsEntry(
        activityId: 200,
        activityName: 'Nizamiye Nöbeti',
        sourceDate: '2026-10-10',
        personnelId: 1,
        personnelName: '1B Personel 1',
        teamId: 1,
        teamName: '1-B Timi',
        duty: 'NÖBETÇİ',
        status: 'onaylandi',
        coveredDates: const ['2026-10-10'],
      ),
    ];

    final filtered = allEntries.where((e) {
      if (e.status != filter.status) return false;
      if (filter.teamId != null && e.teamId != filter.teamId) return false;
      if (filter.duty != null && e.duty != filter.duty) return false;
      return true;
    }).toList();

    return TeamAnalytics(
      filter: filter,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      rosterPersonnel: roster
          .where((p) => filter.teamId == null || p.teamId == filter.teamId),
      currentHeadcount: 5,
      availableDuties: const ['GÜLÜŞKÜR', 'NÖBETÇİ'],
      entries: filtered,
    );
  }

  Finder mainScrollable() => find.descendant(
        of: find.byKey(const ValueKey('analytics-main-scroll')),
        matching: find.byType(Scrollable),
      ).first;

  for (final width in [320.0, 1280.0]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'V3 3-tab analytics screen ($width px, $brightness) renders KPIs, scale filter, matrix cell sheet, and 0-X workload sorting',
        (tester) async {
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                teamAnalyticsProvider.overrideWith(
                  (ref, filter) => Stream.value(buildSampleData(filter)),
                ),
              ],
              child: MaterialApp(
                theme: ThemeData(brightness: brightness),
                home: TeamAnalyticsScreen(initialFilter: october),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Tim Görev Analizi'), findsOneWidget);
          expect(
            find.byKey(const ValueKey('analytics-kpi-strip')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('analytics-insights-strip')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          // Tab 0: both active 1-B and 0-X 2-B are visible.
          final card2 = find.byKey(const ValueKey('team-compare-card-2'));
          await tester.scrollUntilVisible(
            card2,
            200,
            scrollable: mainScrollable(),
          );
          expect(card2, findsOneWidget);

          // Tapping 1-B card opens TeamDetailSheet; duty tile inside opens LedgerCellDetailSheet.
          final team1Tap = find.byKey(const ValueKey('team-compare-tap-1'));
          await tester.scrollUntilVisible(
            team1Tap,
            -180,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(team1Tap);
          await tester.pumpAndSettle();
          await tester.tap(team1Tap);
          await tester.pumpAndSettle();
          final dutyChip =
              find.byKey(const ValueKey('team-duty-chip-1-GÜLÜŞKÜR'));
          expect(dutyChip, findsOneWidget);
          await tester.tap(dutyChip);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('ledger-cell-detail-sheet')),
            findsOneWidget,
          );
          expect(find.text('Tim Görevi'), findsWidgets);
          expect(find.text('1B Personel 1'), findsWidgets);
          Navigator.of(
            tester.element(
              find.byKey(const ValueKey('ledger-cell-detail-sheet')),
            ),
          ).pop();
          await tester.pumpAndSettle();
          Navigator.of(
            tester.element(find.byKey(const ValueKey('team-detail-sheet'))),
          ).pop();
          await tester.pumpAndSettle();

          // Scale filter: Ferdi Görevler hides GÜLÜŞKÜR and keeps NÖBETÇİ (1 X) inside sheet.
          final indivChip = find.byKey(const ValueKey('scale-individualOnly'));
          await tester.scrollUntilVisible(
            indivChip,
            -220,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(indivChip);
          await tester.pumpAndSettle();
          await tester.tap(indivChip);
          await tester.pumpAndSettle();
          await tester.ensureVisible(team1Tap);
          await tester.pumpAndSettle();
          await tester.tap(team1Tap);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('team-duty-chip-1-GÜLÜŞKÜR')),
            findsNothing,
          );
          expect(
            find.byKey(const ValueKey('team-duty-chip-1-NÖBETÇİ')),
            findsOneWidget,
          );
          Navigator.of(
            tester.element(find.byKey(const ValueKey('team-detail-sheet'))),
          ).pop();
          await tester.pumpAndSettle();

          final allChip = find.byKey(const ValueKey('scale-all'));
          await tester.ensureVisible(allChip);
          await tester.pumpAndSettle();
          await tester.tap(allChip);
          await tester.pumpAndSettle();

          // Tab 1 (Tim × Görev Matrisi): tap cross-tab cell -> opens detail sheet directly.
          final tabMatrix = find.byKey(const ValueKey('tab-matrix'));
          await tester.scrollUntilVisible(
            tabMatrix,
            150,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(tabMatrix);
          await tester.pumpAndSettle();
          await tester.tap(tabMatrix);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('team-duty-cross-matrix')),
            findsOneWidget,
          );
          final matrixCell =
              find.byKey(const ValueKey('matrix-cell-1-GÜLÜŞKÜR'));
          await tester.scrollUntilVisible(
            matrixCell,
            150,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(matrixCell);
          await tester.pumpAndSettle();
          await tester.tap(matrixCell);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('ledger-cell-detail-sheet')),
            findsOneWidget,
          );
          Navigator.of(
            tester.element(
              find.byKey(const ValueKey('ledger-cell-detail-sheet')),
            ),
          ).pop();
          await tester.pumpAndSettle();

          // Tab 2 (Personel Yük): lists 0-X personnel and filters by Low/0-X and Streak.
          final tabPersonnel = find.byKey(const ValueKey('tab-personnel'));
          await tester.scrollUntilVisible(
            tabPersonnel,
            -200,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(tabPersonnel);
          await tester.pumpAndSettle();
          await tester.tap(tabPersonnel);
          await tester.pumpAndSettle();

          final lowFilter = find.byKey(const ValueKey('person-filter-low'));
          await tester.scrollUntilVisible(
            lowFilter,
            150,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(lowFilter);
          await tester.pumpAndSettle();
          await tester.tap(lowFilter);
          await tester.pumpAndSettle();
          final zeroPerson = find.byKey(const ValueKey('x-person-50'));
          await tester.scrollUntilVisible(
            zeroPerson,
            150,
            scrollable: mainScrollable(),
          );
          expect(zeroPerson, findsOneWidget);
          expect(find.text('2B Sıfır Görevli'), findsOneWidget);

          final streakFilter =
              find.byKey(const ValueKey('person-filter-streak'));
          await tester.scrollUntilVisible(
            streakFilter,
            -200,
            scrollable: mainScrollable(),
          );
          await tester.ensureVisible(streakFilter);
          await tester.pumpAndSettle();
          await tester.tap(streakFilter);
          await tester.pumpAndSettle();
          final streakPerson = find.byKey(const ValueKey('x-person-1'));
          await tester.scrollUntilVisible(
            streakPerson,
            150,
            scrollable: mainScrollable(),
          );
          expect(streakPerson, findsOneWidget);
          expect(find.byKey(const ValueKey('x-person-50')), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
