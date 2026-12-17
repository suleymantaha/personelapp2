import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';
import 'helpers/monthly_visual_fixture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('V3 KPI strip and cross-tab matrix render cleanly on Android',
      (tester) async {
    await initializeDateFormatting('tr_TR');
    final filter = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamAnalyticsProvider.overrideWith(
            (ref, selected) => Stream.value(monthlyVisualFixture(selected)),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkMilitaryTheme,
          home: TeamAnalyticsScreen(initialFilter: filter, initialTab: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('analytics-kpi-strip')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('team-duty-cross-matrix')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    await binding.takeScreenshot('monthly-matrix-android');
  });
}
