import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/activity_archive_screen.dart';
import 'package:personelapp2/features/activity/services/activity_order_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const preferences = ActivityOrderPreferences();
  final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

  test('manual order is stored and cleared per day', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    expect(await preferences.loadOrder(todayStr), isEmpty);

    await preferences.saveOrder(todayStr, [3, 1, 2]);
    expect(await preferences.loadOrder(todayStr), [3, 1, 2]);
    expect(await preferences.loadOrder('2020-01-01'), isEmpty);

    await preferences.clearOrder(todayStr);
    expect(await preferences.loadOrder(todayStr), isEmpty);
  });

  testWidgets('saved order decides how archive cards are stacked', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activity_card_order_$todayStr': <String>['1', '2'],
    });
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final activities = [
      GunlukFaaliyetTableData(
        id: 1,
        faaliyetAdi: 'Birinci Faaliyet',
        tarih: todayStr,
        olusturanKullanici: 'admin',
        olusturmaTarihi: '',
      ),
      GunlukFaaliyetTableData(
        id: 2,
        faaliyetAdi: 'İkinci Faaliyet',
        tarih: todayStr,
        olusturanKullanici: 'admin',
        olusturmaTarihi: '',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          filteredActivitiesProvider.overrideWith(
            (ref) => Stream.value(activities),
          ),
          historicalPersonnelProvider
              .overrideWith((ref) => Stream.value(const [])),
          allSquadsProvider.overrideWith((ref) => Stream.value(const [])),
          pendingAssignmentsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const MaterialApp(home: ActivityArchiveScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Default sorting puts the newest activity (id 2) first; the saved order
    // must override that and lift id 1 to the top.
    final firstCardTop =
        tester.getTopLeft(find.byKey(const Key('activity-card-1'))).dy;
    final secondCardTop =
        tester.getTopLeft(find.byKey(const Key('activity-card-2'))).dy;
    expect(firstCardTop, lessThan(secondCardTop));

    // The reorder mode swaps the plain list for a draggable one.
    await tester.tap(find.byKey(const Key('activity-reorder-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activity-reorder-list')), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator_rounded), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('archive-reorder-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activity-reorder-list')), findsNothing);
    expect(await preferences.loadOrder(todayStr), [1, 2]);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    final select = find.byKey(const Key('archive-select-visible'));
    final combine = find.byKey(const Key('archive-prepare-cards'));
    final reorder = find.byKey(const Key('archive-reorder-visible'));
    expect(
        tester
            .widget<Scaffold>(find.byType(Scaffold).first)
            .bottomNavigationBar,
        isNull);
    expect(tester.getCenter(select).dy, tester.getCenter(combine).dy);
    expect(tester.getCenter(combine).dy, tester.getCenter(reorder).dy);
    expect(tester.getCenter(select).dx, lessThan(tester.getCenter(combine).dx));
    expect(
        tester.getCenter(combine).dx, lessThan(tester.getCenter(reorder).dx));
    expect(find.text('Günün çıktısını al'), findsNothing);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Günün çıktısını al'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('archive-export-selected')), findsOneWidget);
    await tester.tap(find.byKey(const Key('activity-selection-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('archive-reorder-visible')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('archive-reorder-close')), findsOneWidget);
    await tester.tap(find.byKey(const Key('archive-reorder-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activity-reorder-list')), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
