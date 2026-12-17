import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/dashboard/presentation/dashboard_screen.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_bento_module_card.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  Future<void> pumpDashboard(
    WidgetTester tester,
    UserSessionState session,
  ) async {
    final router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/personnel-management',
          builder: (context, state) =>
              const Scaffold(body: Text('Personel yönetimi hedefi')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userSessionProvider.overrideWith((ref) => session),
          pendingAssignmentsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  testWidgets('admin sees Bento hub with quick text/OCR import and 4 core modules',
      (tester) async {
    await pumpDashboard(
      tester,
      const UserSessionState(username: 'admin', role: UserRole.admin),
    );

    expect(find.byKey(const ValueKey('dashboard-action-grid')), findsOneWidget);
    expect(find.byType(DashboardBentoModuleCard), findsNWidgets(4));
    expect(find.byKey(const ValueKey('dashboard-action-activity-form')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-action-bulk-text')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-action-bulk-ocr')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-backup-pill')), findsOneWidget);
    expect(find.text('Faaliyet Arşivi'), findsOneWidget);
    expect(find.text('Tim Görev Analizi'), findsOneWidget);
    expect(find.text('Aylık Matris'), findsOneWidget);
    expect(find.text('TEMGÜNDRAP'), findsOneWidget);
    expect(find.text('Personel & Tim'), findsOneWidget);
    expect(find.text('Bekleyen Onaylar'), findsNothing);
  });

  testWidgets('non-admin hides bulk import and backup controls while keeping modules',
      (tester) async {
    await pumpDashboard(
      tester,
      const UserSessionState(username: 'tim', role: UserRole.teamCommander),
    );

    expect(find.byType(DashboardBentoModuleCard), findsNWidgets(4));
    expect(find.byKey(const ValueKey('dashboard-action-bulk-text')), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-action-bulk-ocr')), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-backup-pill')), findsNothing);
    expect(find.text('Faaliyet Arşivi'), findsOneWidget);
    expect(find.text('Tim Görev Analizi'), findsOneWidget);
    expect(find.text('Kadro Durumu'), findsOneWidget);
  });

  testWidgets('dashboard keeps one personnel entry point and handles responsive viewports',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpDashboard(
      tester,
      const UserSessionState(username: 'admin', role: UserRole.admin),
    );

    for (final size in const <Size>[
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(600, 960),
      Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Taşma oluştu: $size');
    }

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();

    expect(find.text('Personel & Tim'), findsOneWidget);
    await tester.ensureVisible(find.text('Personel & Tim'));
    await tester.tap(find.text('Personel & Tim'));
    await tester.pumpAndSettle();

    expect(find.text('Personel yönetimi hedefi'), findsOneWidget);
  });

  testWidgets('dashboard handles textScaleFactor 1.3 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpDashboard(
      tester,
      const UserSessionState(username: 'admin', role: UserRole.admin),
    );

    for (final size in const <Size>[
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(600, 960),
      Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Taşma oluştu: $size at 1.3 text scale',
      );
    }
  });
}
