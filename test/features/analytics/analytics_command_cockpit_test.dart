import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/analytics_command_cockpit.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';

void main() {
  final october = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');

  TeamAnalytics buildCockpitFixture(AnalyticsFilter filter) {
    final roster = <AnalyticsRosterPerson>[
      for (var i = 1; i <= 3; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: '1.Tim Üye $i',
          rank: i == 1 ? 'J.Astsb.Çvş.' : 'Uzm.J.Çvş.',
          sortOrder: i,
          teamId: 1,
          teamName: '1. Tim',
        ),
      for (var i = 11; i <= 13; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: '2.Tim Üye $i',
          rank: 'Uzm.J.Çvş.',
          sortOrder: i,
          teamId: 2,
          teamName: '2. Tim',
        ),
      const AnalyticsRosterPerson(
        personnelId: 99,
        personnelName: 'Karargah Nöbetçi Subay',
        rank: 'J.Ütğm.',
        sortOrder: 1,
        teamId: null,
        teamName: 'Tim dışı',
      ),
    ];

    final entries = <AnalyticsEntry>[
      // 1. Tim: person 1 has 19 X (near 20-X!), person 2 & 3 have 14 X on HEYBET up to Oct 20
      for (var d = 2; d <= 15; d++)
        for (var pid = 1; pid <= 3; pid++)
          AnalyticsEntry(
            activityId: 100 + d,
            activityName: 'Heybet Görevi',
            sourceDate: '2026-10-${d.toString().padLeft(2, '0')}',
            personnelId: pid,
            personnelName: '1.Tim Üye $pid',
            rank: pid == 1 ? 'J.Astsb.Çvş.' : 'Uzm.J.Çvş.',
            sortOrder: pid,
            teamId: 1,
            teamName: '1. Tim',
            duty: 'HEYBET',
            status: 'onaylandi',
            coveredDates: ['2026-10-${d.toString().padLeft(2, '0')}'],
          ),
      for (var d = 16; d <= 20; d++)
        AnalyticsEntry(
          activityId: 200 + d,
          activityName: 'Kule Nöbeti',
          sourceDate: '2026-10-${d.toString().padLeft(2, '0')}',
          personnelId: 1,
          personnelName: '1.Tim Üye 1',
          rank: 'J.Astsb.Çvş.',
          sortOrder: 1,
          teamId: 1,
          teamName: '1. Tim',
          duty: 'KULE NÖB.',
          status: 'onaylandi',
          coveredDates: ['2026-10-${d.toString().padLeft(2, '0')}'],
        ),
      // 2. Tim: lighter load (3 days of GÜLÜŞKÜR for active members 11..12 ending Oct 17 -> 3 days rest by Oct 20; member 13 is on full-month leave)
      for (var d = 15; d <= 17; d++)
        for (var pid = 11; pid <= 12; pid++)
          AnalyticsEntry(
            activityId: 300 + d,
            activityName: 'Gülüşkür Görevi',
            sourceDate: '2026-10-${d.toString().padLeft(2, '0')}',
            personnelId: pid,
            personnelName: '2.Tim Üye $pid',
            rank: 'Uzm.J.Çvş.',
            sortOrder: pid,
            teamId: 2,
            teamName: '2. Tim',
            duty: 'GÜLÜŞKÜR',
            status: 'onaylandi',
            coveredDates: ['2026-10-${d.toString().padLeft(2, '0')}'],
          ),
      // Outside-team (Tim Dışı) officer duty
      for (var d = 10; d <= 12; d++)
        AnalyticsEntry(
          activityId: 400 + d,
          activityName: 'Nöbetçi Subaylığı',
          sourceDate: '2026-10-${d.toString().padLeft(2, '0')}',
          personnelId: 99,
          personnelName: 'Karargah Nöbetçi Subay',
          rank: 'J.Ütğm.',
          sortOrder: 1,
          teamId: null,
          teamName: 'Tim dışı',
          duty: 'NÖB. SB.',
          status: 'onaylandi',
          coveredDates: ['2026-10-${d.toString().padLeft(2, '0')}'],
        ),
    ];

    return TeamAnalytics(
      filter: filter,
      teams: const {1: '1. Tim', 2: '2. Tim'},
      rosterPersonnel: roster,
      leaveDaysByPersonnel: const {13: 31}, // person 13 on full-month leave
      currentHeadcount: 7,
      entries: entries,
    );
  }

  test(
      'AnalyticsCommandCockpit computes next-squad recommendation, rest days, near-20X counts, and outside-team summary',
      () {
    final ledger = PeriodDutyLedger.fromAnalytics(buildCockpitFixture(october));
    final cockpit = AnalyticsCommandCockpit.fromLedger(
      ledger,
      referenceDate: '2026-10-20',
    );

    expect(cockpit.recommendation, isNotNull);
    expect(cockpit.recommendation!.team.teamId, 2);
    expect(cockpit.recommendation!.restDays, 3);
    expect(cockpit.recommendation!.availableCount, 2);
    expect(cockpit.recommendation!.rosterCount, 3);

    final snap1 = cockpit.snapshotForTeam(1)!;
    expect(snap1.near20XCount, 1);
    expect(snap1.restDays, 0);
    expect(snap1.lastDuty, 'KULE NÖB.');
    expect(snap1.availableCount, 3);

    final snap2 = cockpit.snapshotForTeam(2)!;
    expect(snap2.near20XCount, 0);
    expect(snap2.restDays, 3);
    expect(snap2.lastDuty, 'GÜLÜŞKÜR');
    expect(snap2.availableCount, 2);

    expect(cockpit.exceptions.near20XCount, 1);
    expect(cockpit.outsideTeam, isNotNull);
    expect(cockpit.outsideTeam!.personnelCount, 1);
    expect(cockpit.outsideTeam!.totalXDays, 3);
  });

  testWidgets(
      'UI 1 Command Cockpit renders recommendation hero, clean dual-bar cards without outer duty chip clutter, outside-team row, and 20-X filter',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamAnalyticsProvider.overrideWith(
            (ref, filter) => Stream.value(buildCockpitFixture(filter)),
          ),
        ],
        child: MaterialApp(home: TeamAnalyticsScreen(initialFilter: october)),
      ),
    );
    await tester.pumpAndSettle();

    // Command Hero recommends 2. Tim and hides rainbow duty chips from main cards
    expect(
      find.byKey(const ValueKey('analytics-command-recommendation')),
      findsOneWidget,
    );
    expect(find.textContaining('2. Tim'), findsWidgets);
    expect(find.byKey(const ValueKey('team-dual-bar-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('team-duty-chip-1-HEYBET')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('outside-team-summary-card')),
      findsOneWidget,
    );

    // Tapping 1. Tim opens TeamDetailSheet where equal-width 2-col duty chips live
    final team1Tap = find.byKey(const ValueKey('team-compare-tap-1'));
    await tester.ensureVisible(team1Tap);
    await tester.pumpAndSettle();
    await tester.tap(team1Tap);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('team-detail-sheet')), findsOneWidget);
    final heybetTile = find.byKey(const ValueKey('team-duty-chip-1-HEYBET'));
    final kuleTile = find.byKey(const ValueKey('team-duty-chip-1-KULE NÖB.'));
    expect(heybetTile, findsOneWidget);
    expect(kuleTile, findsOneWidget);
    expect(tester.getRect(heybetTile).width, tester.getRect(kuleTile).width);

    Navigator.of(
      tester.element(find.byKey(const ValueKey('team-detail-sheet'))),
    ).pop();
    await tester.pumpAndSettle();

    // Switch to Personel & 20-X tab and filter by 20-X Yakın (>= 18 X)
    await tester.tap(find.byKey(const ValueKey('tab-personnel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('person-filter-near20x')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('x-person-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-person-2')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
