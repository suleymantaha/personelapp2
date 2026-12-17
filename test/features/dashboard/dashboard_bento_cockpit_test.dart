import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/navigation/app_routes.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/dashboard/presentation/dashboard_screen.dart';
import 'package:personelapp2/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.ensureSeeded();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedTodayAndTomorrow({required bool completeTomorrow}) async {
    final teamId = await db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: '1-B Timi',
            olusturmaTarihi: '2026-01-01',
          ),
        );
    final p1 = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Ali Kaya',
            rutbe: 'J.Uzm.Çvş.',
            birlik: 'Tabur',
            timId: Value(teamId),
            kayitTarihi: '2026-01-01',
          ),
        );
    final p2 = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Veli Demir',
            rutbe: 'J.Uzm.Çvş.',
            birlik: 'Tabur',
            timId: Value(teamId),
            kayitTarihi: '2026-01-01',
          ),
        );

    final todayHeybet = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Heybet',
            tarih: '2026-12-18',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-17',
          ),
        );
    final todayNobet = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Nöbet',
            tarih: '2026-12-18',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-17',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: todayHeybet,
            personelId: p1,
            gorevTimId: Value(teamId),
            gorevVeyaIzin: 'HEYBET',
            durum: 'onaylandi',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: todayNobet,
            personelId: p2,
            gorevTimId: Value(teamId),
            gorevVeyaIzin: 'NÖBETÇİ',
            durum: 'onaylandi',
          ),
        );

    final tomorrowHeybet = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Heybet',
            tarih: '2026-12-19',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-12-18',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: tomorrowHeybet,
            personelId: p1,
            gorevTimId: Value(teamId),
            gorevVeyaIzin: 'HEYBET',
            durum: 'onaylandi',
          ),
        );

    if (completeTomorrow) {
      final tomorrowNobet = await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'Nöbet',
              tarih: '2026-12-19',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-12-18',
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: tomorrowNobet,
              personelId: p2,
              gorevTimId: Value(teamId),
              gorevVeyaIzin: 'NÖBETÇİ',
              durum: 'onaylandi',
            ),
          );
    }
  }

  Future<List<String>> pumpBento(
    WidgetTester tester, {
    UserRole role = UserRole.admin,
    ThemeMode mode = ThemeMode.dark,
    Size size = const Size(390, 844),
    double textScale = 1.0,
    FakeViewPadding? padding,
  }) async {
    final navigated = <String>[];
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    if (padding != null) {
      tester.view.padding = padding;
      addTearDown(tester.view.resetPadding);
    }
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, __) => const DashboardScreen(),
        ),
        for (final path in [
          AppRoutes.activityForm,
          AppRoutes.monthlyMatrix,
          AppRoutes.teamAnalytics,
          AppRoutes.watchRoster,
          AppRoutes.temgundrap,
          AppRoutes.activityArchive,
          AppRoutes.personnelManagement,
          AppRoutes.rosterOutput,
          AppRoutes.pendingApprovals,
        ])
          GoRoute(
            path: path,
            builder: (_, state) {
              navigated.add(state.uri.toString());
              return Scaffold(body: Text('route:${state.uri}'));
            },
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dashboardClockProvider.overrideWithValue(DateTime(2026, 12, 18, 10)),
          userSessionProvider.overrideWith(
            (_) => UserSessionState(username: 'admin', role: role),
          ),
          pendingAssignmentsProvider.overrideWith(
            (_) => Stream.value(const []),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.militaryTheme,
          darkTheme: AppTheme.darkMilitaryTheme,
          themeMode: mode,
          locale: const Locale('tr', 'TR'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return navigated;
  }

  testWidgets(
    'auto-focuses tomorrow when today is populated and tomorrow has missing cards',
    (tester) async {
      await seedTodayAndTomorrow(completeTomorrow: false);
      final routes = await pumpBento(tester);

      expect(find.byKey(const ValueKey('dashboard-day-plan-card')), findsOneWidget);
      expect(find.text('1 Eksik'), findsOneWidget);
      expect(find.text('+ Gir'), findsOneWidget);
      expect(find.text('1 Atanmamış →'), findsOneWidget);

      // Tapping unassigned pill opens sheet with Veli Demir.
      await tester.tap(find.byKey(const ValueKey('dashboard-unassigned-pill')));
      await tester.pumpAndSettle();
      expect(find.text('Veli Demir'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('unassigned-sheet-assign-button')));
      await tester.pumpAndSettle();
      expect(routes.last, '/activity-form?date=2026-12-19');
    },
  );

  testWidgets(
    'shows export-ready pill for tomorrow when all expected cards exist and routes to output',
    (tester) async {
      await seedTodayAndTomorrow(completeTomorrow: true);
      final routes = await pumpBento(tester);

      await tester.tap(find.byKey(const ValueKey('dashboard-tab-tomorrow')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-tomorrow-export-pill')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('dashboard-tomorrow-export-pill')),
      );
      await tester.pumpAndSettle();
      expect(routes.last, '/roster-output?date=2026-12-19');
    },
  );

  testWidgets('quick chips open 20-X matrix tab and WatchRoster directly', (
    tester,
  ) async {
    await seedTodayAndTomorrow(completeTomorrow: false);
    final routes = await pumpBento(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('dashboard-chip-matrix-x')),
    );
    await tester.tap(find.byKey(const ValueKey('dashboard-chip-matrix-x')));
    await tester.pumpAndSettle();
    expect(routes.last, '/monthly-matrix?tab=x');
  });

  testWidgets('watch roster chip navigates to /watch-roster', (tester) async {
    await seedTodayAndTomorrow(completeTomorrow: false);
    final routes = await pumpBento(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('dashboard-chip-watch-roster')),
    );
    await tester.tap(
      find.byKey(const ValueKey('dashboard-chip-watch-roster')),
    );
    await tester.pumpAndSettle();
    expect(routes.last, '/watch-roster');
  });

  testWidgets('stretches Bento layout to fill tall 20:9 phone viewport without bottom gap', (
    tester,
  ) async {
    await seedTodayAndTomorrow(completeTomorrow: false);
    await pumpBento(tester, size: const Size(412, 915), textScale: 1.0);

    final viewportBottom = tester
        .getRect(find.byKey(const ValueKey('dashboard-bento-scroll')))
        .bottom;
    final dockBottom = tester
        .getRect(find.byKey(const ValueKey('dashboard-action-personnel')))
        .bottom;
    expect(dockBottom, greaterThanOrEqualTo(viewportBottom - 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'fits completely on a single screen with zero scroll on ELI-NX9 (369.2x819.7 @ 1.15x)',
    (tester) async {
      await seedTodayAndTomorrow(completeTomorrow: false);
      await pumpBento(
        tester,
        size: const Size(369.2, 819.7),
        textScale: 1.15,
        padding: const FakeViewPadding(top: 40, bottom: 24),
      );

      final scrollFinder = find.byKey(const ValueKey('dashboard-bento-scroll'));
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: scrollFinder, matching: find.byType(Scrollable)).first,
      );
      expect(scrollable.position.maxScrollExtent, equals(0));

      final viewportBottom = tester.getRect(scrollFinder).bottom;
      final dockBottom = tester
          .getRect(find.byKey(const ValueKey('dashboard-action-personnel')))
          .bottom;
      expect(dockBottom, lessThanOrEqualTo(viewportBottom));
      expect(dockBottom, greaterThanOrEqualTo(viewportBottom - 20));

      // Verify exact 50/50 vertical column alignment across all Bento rows.
      final heroRight = tester
          .getRect(find.byKey(const ValueKey('dashboard-action-activity-form')))
          .right;
      final matrixRight = tester
          .getRect(find.byKey(const ValueKey('dashboard-module-matrix')))
          .right;
      final dockRight = tester
          .getRect(find.byKey(const ValueKey('dashboard-action-personnel')))
          .right;
      expect((heroRight - matrixRight).abs(), lessThan(0.5));
      expect((dockRight - matrixRight).abs(), lessThan(0.5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('zero overflow across viewports, textScale 1.3, light and dark', (
    tester,
  ) async {
    await seedTodayAndTomorrow(completeTomorrow: false);
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(844, 390),
        Size(1280, 800),
      ]) {
        await pumpBento(tester, mode: mode, size: size, textScale: 1.3);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at $size ($mode)',
        );
      }
    }
  });
}
