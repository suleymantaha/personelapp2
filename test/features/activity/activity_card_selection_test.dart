import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_summary_card.dart';

void main() {
  testWidgets('long press starts selection and selected-mode tap toggles', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    var longPressCount = 0;
    var toggleCount = 0;
    const activity = GunlukFaaliyetTableData(
      id: 42,
      faaliyetAdi: 'Günlük Tüm Faaliyetler',
      tarih: '2026-07-28',
      olusturanKullanici: 'admin',
      olusturmaTarihi: '',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          userSessionProvider.overrideWith((ref) =>
              const UserSessionState(username: 'admin', role: UserRole.admin)),
          allPersonnelProvider.overrideWith((ref) => Stream.value(const [])),
          allSquadsProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ActivityCard(
              activity: activity,
              onDateChanged: (_) {},
              selectionMode: true,
              isSelected: true,
              onLongPress: () => longPressCount++,
              onSelectionToggle: () => toggleCount++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final card = find.byKey(const Key('activity-card-42'));
    expect(card, findsOneWidget);
    expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);

    await tester.longPress(card);
    await tester.pump();
    expect(longPressCount, 1);

    await tester.tap(card);
    await tester.pump();
    expect(toggleCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('approved activity keeps status icon but hides redundant badge', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const activity = GunlukFaaliyetTableData(
      id: 91,
      faaliyetAdi: 'GÖREVLİ',
      tarih: '2026-10-15',
      olusturanKullanici: 'admin',
      olusturmaTarihi: '',
    );
    await database.into(database.gunlukFaaliyetTable).insert(activity);
    final personnelId = await database.into(database.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Test Personeli',
            rutbe: 'J.Uzm.Çvş.',
            birlik: 'K.H',
            kayitTarihi: '2026-10-15',
          ),
        );
    await database.into(database.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: activity.id,
            personelId: personnelId,
            gorevVeyaIzin: 'GÖREVLİ',
            durum: 'onaylandi',
          ),
        );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        userSessionProvider.overrideWith((ref) =>
            const UserSessionState(username: 'admin', role: UserRole.admin)),
        allPersonnelProvider.overrideWith((ref) => Stream.value(const [])),
        allSquadsProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: ActivityCard(activity: activity, onDateChanged: (_) {}),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('GÖREVLİ'), findsOneWidget);
    expect(find.text('ONAYLANDI'), findsNothing);
    expect(find.text('1 onaylı'), findsNothing);
    expect(tester.getSize(find.byKey(const Key('activity-card-91'))).height,
        lessThanOrEqualTo(80));
    expect(find.byIcon(Icons.event_available_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Dispose Drift listeners and flush their zero-duration close timers.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  });

  for (final width in [320.0, 360.0, 520.0, 800.0]) {
    testWidgets('long activity title stays readable at ${width.toInt()} px', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      const activity = GunlukFaaliyetTableData(
        id: 81,
        faaliyetAdi:
            'Günlük Tüm Faaliyetler ve Uzun Süreli Koordinasyon Toplantısı',
        tarih: '2026-07-31',
        olusturanKullanici: 'Admin (Toplu Aktarım ve Arşiv Kullanıcısı)',
        olusturmaTarihi: '',
      );
      await database.into(database.gunlukFaaliyetTable).insert(activity);
      final personId = await database.into(database.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Uzun İsimli Test Personeli',
              rutbe: 'Astsubay',
              birlik: 'Merkez',
              kayitTarihi: '2026-07-31',
            ),
          );
      await database.into(database.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: activity.id,
              personelId: personId,
              gorevVeyaIzin: 'GÖREVLİ',
              durum: 'beklemede',
            ),
          );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(database),
            userSessionProvider.overrideWith(
              (ref) => const UserSessionState(
                username: 'admin',
                role: UserRole.admin,
              ),
            ),
            allPersonnelProvider.overrideWith((ref) => Stream.value(const [])),
            allSquadsProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActivityCard(activity: activity, onDateChanged: (_) {}),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      final title = tester.widget<Text>(find.text(activity.faaliyetAdi));
      expect(title.softWrap, isNot(false));
      expect(title.maxLines, isNull);
      expect(tester.getSize(find.text(activity.faaliyetAdi)).width,
          lessThan(width));
      expect(find.text('1 bekleyen'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      expect(find.byType(ExpansionTile), findsNothing);

      // Compact action menus stay accessible at all responsive widths.
      expect(find.byKey(const Key('activity-actions-81')), findsOneWidget);
      expect(find.byIcon(Icons.edit_calendar_outlined), findsNothing);
      await tester.tap(find.byKey(const Key('activity-actions-81')));
      await tester.pumpAndSettle();
      expect(find.text('Faaliyet adını değiştir'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
    });
  }
}
