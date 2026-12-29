import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('Tab 1 search query filters PersonnelXView rows by Turkish name',
      (tester) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const squads = [
      TimTableData(id: 1, timAdi: '1-A Timi', olusturmaTarihi: ''),
      TimTableData(id: 2, timAdi: '2-B Timi', olusturmaTarihi: ''),
    ];
    const personnel = [
      PersonelTableData(
        id: 10,
        adSoyad: 'İSMAİL ÖZTÜRK',
        rutbe: 'J.Asb.Üçvş.',
        birlik: '',
        timId: 1,
        kayitTarihi: '2026-01-01',
        aktif: true,
        isDemo: false,
      ),
      PersonelTableData(
        id: 20,
        adSoyad: 'AYŞE ÇELİK',
        rutbe: 'J.Uzm.Çvş.',
        birlik: '',
        timId: 2,
        kayitTarihi: '2026-01-01',
        aktif: true,
        isDemo: false,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          historicalPersonnelProvider.overrideWith(
            (ref) => Stream.value(personnel),
          ),
          allSquadsProvider.overrideWith((ref) => Stream.value(squads)),
          monthlyMatrixProvider.overrideWith((ref, month) => Stream.value({})),
          teamAnalyticsProvider.overrideWith(
            (ref, filter) => Stream.value(
              TeamAnalytics(
                filter: filter,
                teams: const {1: '1-A Timi', 2: '2-B Timi'},
                rosterPersonnel: const [
                  AnalyticsRosterPerson(
                    personnelId: 10,
                    personnelName: 'İSMAİL ÖZTÜRK',
                    rank: 'J.Asb.Üçvş.',
                    teamId: 1,
                    teamName: '1-A Timi',
                  ),
                  AnalyticsRosterPerson(
                    personnelId: 20,
                    personnelName: 'AYŞE ÇELİK',
                    rank: 'J.Uzm.Çvş.',
                    teamId: 2,
                    teamName: '2-B Timi',
                  ),
                ],
                entries: [
                  AnalyticsEntry(
                    activityId: 1,
                    activityName: 'HEYBET',
                    sourceDate: filter.start,
                    personnelId: 10,
                    personnelName: 'İSMAİL ÖZTÜRK',
                    rank: 'J.Asb.Üçvş.',
                    teamId: 1,
                    teamName: '1-A Timi',
                    duty: 'HEYBET',
                    status: 'onaylandi',
                    coveredDates: [filter.start],
                  ),
                  AnalyticsEntry(
                    activityId: 2,
                    activityName: 'DEVRIYE',
                    sourceDate: filter.start,
                    personnelId: 20,
                    personnelName: 'AYŞE ÇELİK',
                    rank: 'J.Uzm.Çvş.',
                    teamId: 2,
                    teamName: '2-B Timi',
                    duty: 'DEVRIYE',
                    status: 'onaylandi',
                    coveredDates: [filter.start],
                  ),
                ],
              ),
            ),
          ),
        ],
        child: const MaterialApp(home: MonthlyMatrixScreen(initialTab: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('x-group-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-group-2')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('matrix-personnel-search')),
      'ismail ozturk',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('x-group-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('x-group-2')), findsNothing);

    await tester.tap(find.text('1-A Timi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('İSMAİL ÖZTÜRK'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('matrix-personnel-search')),
      'olmayan kisi',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('x-group-1')), findsNothing);
    expect(find.byKey(const ValueKey('x-group-2')), findsNothing);
  });
}
