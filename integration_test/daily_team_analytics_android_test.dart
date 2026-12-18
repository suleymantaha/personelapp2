import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/analytics/data/team_analytics_repository.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';
import 'helpers/daily_analytics_fixture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('daily teams, duty details and continuation remain read-only',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final team = await seedDailyAnalytics(db);
    const admin = UserSessionState(username: 'test', role: UserRole.admin);
    Future<List<Object?>> snapshot() async => [
          await db.select(db.faaliyetPersonelAtamaTable).get(),
          await db.select(db.gunlukFaaliyetTable).get(),
          await db.select(db.personelTable).get(),
          await db.select(db.timTable).get(),
          await db.select(db.timUyelikGecmisiTable).get(),
        ];
    final before = await snapshot();
    final filter = AnalyticsFilter(start: '2026-10-23', end: '2026-10-23');
    final repository = TeamAnalyticsRepository(db);
    final result = await repository.load(filter, admin);
    expect(result.forTeam(team).metrics.participations, 2);
    expect(result.forTeam(team).metrics.uniquePersonnel, 2);
    expect(result.unknownTeamAssignments, 1);

    Future<void> render(AnalyticsFilter selected, ThemeMode mode) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userSessionProvider.overrideWith((ref) => admin),
        ],
        child: MaterialApp(
          themeMode: mode,
          theme: AppTheme.militaryTheme,
          darkTheme: AppTheme.darkMilitaryTheme,
          home: TeamAnalyticsScreen(initialFilter: selected),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await render(filter, ThemeMode.dark);
    expect(find.byKey(ValueKey('team-compare-card-$team')), findsOneWidget);
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    await binding.takeScreenshot('teams-comparison-dark');

    final teamTap = find.byKey(ValueKey('team-compare-tap-$team'));
    await tester.ensureVisible(teamTap);
    await tester.pumpAndSettle();
    await tester.tap(teamTap);
    await tester.pumpAndSettle();
    final duty = find.byKey(ValueKey('team-duty-chip-$team-HAZIR KITA'));
    await tester.ensureVisible(duty);
    await tester.pumpAndSettle();
    await tester.tap(duty);
    await tester.pumpAndSettle();
    expect(find.text('ÖRNEK PERSONEL A'), findsWidgets);
    expect(find.text('ÖRNEK PERSONEL B'), findsWidgets);
    await binding.takeScreenshot('daily-duty-details-dark');
    expect(tester.takeException(), isNull);

    await render(
      AnalyticsFilter(start: '2026-10-24', end: '2026-10-24'),
      ThemeMode.light,
    );
    expect(find.byKey(ValueKey('team-compare-card-$team')), findsOneWidget);
    await tester.ensureVisible(teamTap);
    await tester.pumpAndSettle();
    await tester.tap(teamTap);
    await tester.pumpAndSettle();
    final continued = find.byKey(ValueKey('team-duty-chip-$team-HAZIR KITA'));
    await tester.ensureVisible(continued);
    await tester.pumpAndSettle();
    await tester.tap(continued);
    await tester.pumpAndSettle();
    expect(find.textContaining('Önceki günden devam'), findsWidgets);
    expect(find.text('ÖRNEK PERSONEL A'), findsWidgets);
    await binding.takeScreenshot('continued-duty-light');
    expect(await snapshot(), before);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
