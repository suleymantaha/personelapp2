import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/daily_batch_output_screen.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _waitFor(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 100 && target.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
  });

  testWidgets(
      'DailyBatchOutputScreen supports month view, group tabs, day edit and adding 3rd group',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.runAsync(() async {
      await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
              kullaniciAdi: 'admin',
              rol: 'yönetici',
            ),
          );
      final p1 = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Ali Yılmaz',
              rutbe: 'J.Uzm.Çvş.',
              birlik: '1. Tim',
              kayitTarihi: '',
            ),
          );
      final p2 = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Veli Demir',
              rutbe: 'J.Astsb.Kd.Çvş.',
              birlik: '2. Tim',
              kayitTarihi: '',
            ),
          );

      Future<void> addCard(String date, String name, int personelId) async {
        final cid = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: name,
                tarih: date,
                olusturanKullanici: 'admin',
                olusturmaTarihi: '',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: cid,
                personelId: personelId,
                gorevVeyaIzin: name,
                durum: 'onaylandi',
              ),
            );
      }

      await addCard('2026-11-01', 'Heybet', p1);
      await addCard('2026-11-01', 'Nöbet', p2);
      await addCard('2026-11-02', 'Heybet', p1);
      await addCard('2026-11-02', 'Kule Nöbet', p2);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userSessionProvider.overrideWith(
            (ref) => const UserSessionState(
              username: 'admin',
              role: UserRole.admin,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DailyBatchOutputScreen(
            initialDate: '2026-11-01',
            onApplyGroup: (_, __, ___) {},
          ),
        ),
      ),
    );

    // 1. Single-day view loads both default groups and quick-add button.
    await _waitFor(tester, find.byKey(const Key('daily-batch-add-group-btn')));
    expect(find.text('Heybet'), findsAtLeastNWidgets(1));
    expect(find.text('Nöbet-Hazır Kıta-Gülüşkür-Heybet Akşam'),
        findsOneWidget);

    // 2. Switch to Month mode -> shows month navigator, group tabs, and day tiles.
    await tester.tap(find.text('Ay'));
    await _waitFor(tester, find.byKey(const Key('daily-batch-group-tab-0')));
    expect(find.text('Kasım 2026'), findsOneWidget);
    expect(find.byKey(const Key('daily-batch-group-tab-1')), findsOneWidget);
    expect(find.byKey(const Key('daily-batch-add-group-chip')), findsOneWidget);
    expect(find.text('1 Kasım Pazar'), findsOneWidget);
    expect(find.text('2 Kasım Pazartesi'), findsOneWidget);

    // 3. Tap a day tile in month mode to open card editor sheet.
    await tester.tap(find.text('1 Kasım Pazar'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsWidgets);
    // Close editor sheet.
    Navigator.of(tester.element(find.byType(CheckboxListTile).first)).pop();
    await tester.pumpAndSettle();

    // 4. Add a 3rd group via quick button and verify tab 2 appears.
    await tester.tap(find.byKey(const Key('daily-batch-add-group-chip')));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Kule Nöbet');
    await tester.enterText(fields.at(1), 'KULE');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('daily-batch-group-tab-2')),
      200,
      scrollable: find.byType(Scrollable).at(1),
    );
    expect(find.byKey(const Key('daily-batch-group-tab-2')), findsOneWidget);
  });
}
