import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/dashboard/presentation/dashboard_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('Watch roster shortcut sits inside analytics Bento card', (
    tester,
  ) async {
    final router = GoRouter(initialLocation: '/', routes: [
      GoRoute(path: '/', builder: (_, state) => const DashboardScreen()),
      GoRoute(
        path: '/watch-roster',
        builder: (_, state) =>
            const Scaffold(body: Text('Aylık nöbet hedefi')),
      ),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(overrides: [
      userSessionProvider.overrideWith((ref) =>
          const UserSessionState(username: 'test', role: UserRole.admin)),
      pendingAssignmentsProvider.overrideWith((ref) => Stream.value(const [])),
    ], child: MaterialApp.router(routerConfig: router)));
    await tester.pumpAndSettle();

    expect(find.text('Tim Görev Analizi'), findsOneWidget);
    expect(find.text('Aylık Matris'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-chip-watch-roster')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('dashboard-chip-watch-roster')),
    );
    await tester.tap(find.byKey(const ValueKey('dashboard-chip-watch-roster')));
    await tester.pumpAndSettle();
    expect(find.text('Aylık nöbet hedefi'), findsOneWidget);
  });
}
