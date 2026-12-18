import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('320px 1.3x scaled V3 screen and detail sheet $brightness',
        (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final day = AnalyticsFilter(start: '2026-10-23', end: '2026-10-23');
      final entry = AnalyticsEntry(
        activityId: 1,
        activityName: 'Uzun Faaliyet Kartı',
        sourceDate: day.start,
        personnelId: 1,
        personnelName: 'Uzun Personel Adı',
        teamId: 1,
        teamName: '1-B Timi',
        duty: 'NÖBETÇİ HEYETİ',
        status: 'onaylandi',
        coveredDates: [day.start],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            teamAnalyticsProvider.overrideWith(
              (ref, filter) => Stream.value(
                TeamAnalytics(
                  filter: filter,
                  entries: [entry],
                  teams: const {1: '1-B Timi'},
                  duplicateAssignments: 2,
                  possibleDuplicateActivities: 1,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: TeamAnalyticsScreen(initialFilter: day),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final mainScroll = find
          .descendant(
            of: find.byKey(const ValueKey('analytics-main-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;

      final teamTap = find.byKey(const ValueKey('team-compare-tap-1'));
      await tester.scrollUntilVisible(teamTap, 200, scrollable: mainScroll);
      await tester.ensureVisible(teamTap);
      await tester.pumpAndSettle();
      await tester.tap(teamTap);
      await tester.pumpAndSettle();

      final dutyChip =
          find.byKey(const ValueKey('team-duty-chip-1-NÖBETÇİ HEYETİ'));
      await tester.ensureVisible(dutyChip);
      await tester.pumpAndSettle();
      await tester.tap(dutyChip);
      await tester.pumpAndSettle();
      expect(find.text('Uzun Personel Adı'), findsWidgets);
      expect(tester.takeException(), isNull);
      Navigator.of(
        tester.element(find.byKey(const ValueKey('ledger-cell-detail-sheet'))),
      ).pop();
      await tester.pumpAndSettle();
      Navigator.of(
        tester.element(find.byKey(const ValueKey('team-detail-sheet'))),
      ).pop();
      await tester.pumpAndSettle();

      final notice = find.byKey(const ValueKey('analytics-record-checks'));
      await tester.scrollUntilVisible(notice, -150, scrollable: mainScroll);
      await tester.ensureVisible(notice);
      await tester.pumpAndSettle();
      await tester.tap(notice);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('2 tekrarlanan atama tekilleştirildi.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('1 olası mükerrer faaliyet ayrı tutuldu.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('analytics-settings')));
      await tester.pumpAndSettle();
      expect(find.text('Analiz ayarları'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Yenile'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('analytics-settings-close')));
      await tester.pumpAndSettle();
    });
  }
}
