import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';

void main() {
  final october = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');

  TeamAnalytics buildFixture(AnalyticsFilter filter) {
    // Alphabetically "Ahmet Er" would come before "Zeki Komutan",
    // and names have wildly different lengths to catch unaligned Wrap chips.
    const roster = [
      AnalyticsRosterPerson(
        personnelId: 1,
        personnelName: 'Ahmet KISA',
        rank: 'J.Er',
        sortOrder: 3,
        teamId: 1,
        teamName: '1-B Timi',
      ),
      AnalyticsRosterPerson(
        personnelId: 2,
        personnelName: 'Zeki Abdurrahman UZUNSOYADLI',
        rank: 'J.Asb.Üçvş.',
        sortOrder: 1,
        teamId: 1,
        teamName: '1-B Timi',
      ),
      AnalyticsRosterPerson(
        personnelId: 3,
        personnelName: 'Mehmet ORTAİSİM',
        rank: 'J.Uzm.Çvş.',
        sortOrder: 2,
        teamId: 1,
        teamName: '1-B Timi',
      ),
      AnalyticsRosterPerson(
        personnelId: 4,
        personnelName: 'Can SIFIRGÖREV',
        rank: 'J.Er',
        sortOrder: 4,
        teamId: 1,
        teamName: '1-B Timi',
      ),
    ];

    final entries = [
      AnalyticsEntry(
        activityId: 10,
        activityName: 'Gülüşkür Operasyonu',
        sourceDate: '2026-10-04',
        personnelId: 1,
        personnelName: 'Ahmet KISA',
        rank: 'J.Er',
        sortOrder: 3,
        teamId: 1,
        teamName: '1-B Timi',
        duty: 'GÜLÜŞKÜR',
        status: 'onaylandi',
        coveredDates: const ['2026-10-04', '2026-10-05'],
      ),
      AnalyticsEntry(
        activityId: 10,
        activityName: 'Gülüşkür Operasyonu',
        sourceDate: '2026-10-04',
        personnelId: 2,
        personnelName: 'Zeki Abdurrahman UZUNSOYADLI',
        rank: 'J.Asb.Üçvş.',
        sortOrder: 1,
        teamId: 1,
        teamName: '1-B Timi',
        duty: 'GÜLÜŞKÜR',
        status: 'onaylandi',
        coveredDates: const ['2026-10-04', '2026-10-05'],
      ),
      AnalyticsEntry(
        activityId: 10,
        activityName: 'Gülüşkür Operasyonu',
        sourceDate: '2026-10-04',
        personnelId: 3,
        personnelName: 'Mehmet ORTAİSİM',
        rank: 'J.Uzm.Çvş.',
        sortOrder: 2,
        teamId: 1,
        teamName: '1-B Timi',
        duty: 'GÜLÜŞKÜR',
        status: 'onaylandi',
        coveredDates: const ['2026-10-04', '2026-10-05'],
      ),
    ];

    return TeamAnalytics(
      filter: filter,
      teams: const {1: '1-B Timi'},
      rosterPersonnel: roster,
      currentHeadcount: 4,
      entries: entries,
    );
  }

  testWidgets(
      'tapping team card on first UI opens aligned, hierarchy-ordered team personnel sheet',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamAnalyticsProvider.overrideWith(
            (ref, filter) => Stream.value(buildFixture(filter)),
          ),
        ],
        child: MaterialApp(home: TeamAnalyticsScreen(initialFilter: october)),
      ),
    );
    await tester.pumpAndSettle();

    final teamTap = find.byKey(const ValueKey('team-compare-tap-1'));
    await tester.ensureVisible(teamTap);
    await tester.pumpAndSettle();
    await tester.tap(teamTap);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('team-detail-sheet')), findsOneWidget);

    // Verify hierarchy order: 2 (Asb. / sortOrder 1) -> 3 (Uzm. / 2) -> 1 (Er / 3) -> 4 (Er 0-X / 4)
    final row2 = find.byKey(const ValueKey('team-sheet-person-2'));
    final row3 = find.byKey(const ValueKey('team-sheet-person-3'));
    final row1 = find.byKey(const ValueKey('team-sheet-person-1'));
    final row4 = find.byKey(const ValueKey('team-sheet-person-4'));

    expect(row2, findsOneWidget);
    expect(row3, findsOneWidget);
    expect(row1, findsOneWidget);
    expect(row4, findsOneWidget);

    final rect2 = tester.getRect(row2);
    final rect3 = tester.getRect(row3);
    final rect1 = tester.getRect(row1);
    final rect4 = tester.getRect(row4);

    // Strictly ordered top-to-bottom AND strictly aligned left/right edges!
    expect(rect2.top, lessThan(rect3.top));
    expect(rect3.top, lessThan(rect1.top));
    expect(rect1.top, lessThan(rect4.top));
    expect(rect2.left, equals(rect3.left));
    expect(rect3.left, equals(rect1.left));
    expect(rect1.left, equals(rect4.left));
    expect(rect2.width, equals(rect3.width));
    expect(rect3.width, equals(rect1.width));
    expect(rect1.width, equals(rect4.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'duty chip sheet aligns occurrence personnel into equal-width rows sorted by rank/order',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamAnalyticsProvider.overrideWith(
            (ref, filter) => Stream.value(buildFixture(filter)),
          ),
        ],
        child: MaterialApp(home: TeamAnalyticsScreen(initialFilter: october)),
      ),
    );
    await tester.pumpAndSettle();

    final teamTap = find.byKey(const ValueKey('team-compare-tap-1'));
    await tester.ensureVisible(teamTap);
    await tester.pumpAndSettle();
    await tester.tap(teamTap);
    await tester.pumpAndSettle();

    final dutyChip = find.byKey(const ValueKey('team-duty-chip-1-GÜLÜŞKÜR'));
    await tester.ensureVisible(dutyChip);
    await tester.pumpAndSettle();
    await tester.tap(dutyChip);
    await tester.pumpAndSettle();

    final p2 = find.byKey(const ValueKey('occ-person-10-2'));
    final p3 = find.byKey(const ValueKey('occ-person-10-3'));
    final p1 = find.byKey(const ValueKey('occ-person-10-1'));

    final r2 = tester.getRect(p2);
    final r3 = tester.getRect(p3);
    final r1 = tester.getRect(p1);

    // Hierarchy order & equal aligned boxes despite short vs very long names!
    expect(r2.top, lessThan(r3.top));
    expect(r3.top, lessThan(r1.top));
    expect(r2.left, equals(r3.left));
    expect(r3.left, equals(r1.left));
    expect(r2.width, equals(r3.width));
    expect(r3.width, equals(r1.width));
    expect(tester.takeException(), isNull);
  });
}
