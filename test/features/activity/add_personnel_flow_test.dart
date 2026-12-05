import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/add_personnel_dialog.dart';

void main() {
  for (final width in [320.0, 412.0]) {
    for (final existing in [false, true]) {
      testWidgets('multi assignment existing=$existing at width $width', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final db = AppDatabase(NativeDatabase.memory());
    await db.customStatement(
        "INSERT INTO kullanici_table (kullanici_adi, sifre, rol) VALUES ('admin', 'synthetic-test-hash', 'yönetici')");
        addTearDown(db.close);
        final team = await db.into(db.timTable).insert(
              TimTableCompanion.insert(
                timAdi: '1. Tim',
                olusturmaTarihi: '2026-10-03',
              ),
            );
        final person = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Ahmet Yılmaz',
                rutbe: 'J.Asb.',
                birlik: 'Asayiş',
                timId: Value(team),
                kayitTarihi: '2026-10-03',
              ),
            );
        final second = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Mehmet Kaya',
                rutbe: 'J.Asb.',
                birlik: 'Asayiş',
                timId: Value(team),
                kayitTarihi: '2026-10-03',
              ),
            );
        await db.into(db.timUyelikGecmisiTable).insert(
              TimUyelikGecmisiTableCompanion.insert(
                personelId: second,
                timId: Value(team),
                tarih: '2026-10-03',
                islem: 'eklendi',
              ),
            );
        final activityId = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'Uzun isimli arşiv faaliyeti ve gece nöbeti',
                tarih: '2026-10-03',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-10-02',
              ),
            );
        final activity = (await db.select(db.gunlukFaaliyetTable).get()).single;
        final people = await db.select(db.personelTable).get();
        final teams = await db.select(db.timTable).get();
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
              allPersonnelProvider.overrideWith((ref) => Stream.value(people)),
              allSquadsProvider.overrideWith((ref) => Stream.value(teams)),
            ],
            child: MaterialApp(
              theme: AppTheme.militaryTheme,
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<bool>(
                        builder: (_) => AddPersonnelToActivityDialog(
                          activity: activity,
                          isAdmin: true,
                          existingPersonnelIds: existing ? {person} : const {},
                        ),
                      ),
                    ),
                    child: const Text('Arşiv'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Arşiv'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('personnel-search-field')),
          'yilmaz',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('personnel-option-$person')));
        await tester.pumpAndSettle();
        if (existing) {
          expect(find.text('0 personel seçildi'), findsOneWidget);
          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Devam et'),
                )
                .onPressed,
            isNull,
          );
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('Arşiv'), findsOneWidget);
          expect(await db.select(db.faaliyetPersonelAtamaTable).get(), isEmpty);
          expect(tester.takeException(), isNull);
          return;
        }
        if (width == 412) {
          await tester.enterText(
            find.byKey(const Key('personnel-search-field')),
            '',
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(Key('personnel-squad-select-$team')));
        } else {
          await tester.enterText(
            find.byKey(const Key('personnel-search-field')),
            'kaya',
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(Key('personnel-option-$second')));
        }
        await tester.pumpAndSettle();
        expect(find.text('2 personel seçildi'), findsOneWidget);
        await tester.tap(find.text('Devam et'));
        await tester.pumpAndSettle();
        // Archive uses the same expandable team and per-person bottom sheet
        // as the Activity Schedule screen.
        expect(
          find.byKey(const ValueKey('selected-squad-group-1. Tim')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('selected-squad-group-1. Tim')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ValueKey('edit-personnel-$second')));
        await tester.pumpAndSettle();
        expect(find.text('Farklı görev seç'), findsOneWidget);
        expect(find.text('Not ekle veya düzenle'), findsOneWidget);
        await tester.tap(find.text('Farklı görev seç'));
        await tester.pumpAndSettle();
        final dutyOption = find.byKey(
          ValueKey('personnel-duty-$second-${DutyOrLeaveType.nobetci}'),
        );
        await tester.scrollUntilVisible(
          dutyOption,
          75,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(dutyOption);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ValueKey('edit-personnel-$person')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Not ekle veya düzenle'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(ValueKey('personnel-note-$person')),
          'Kapı nöbeti',
        );
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();

        // The note is retained if the same person is edited again.
        await tester.tap(find.byKey(ValueKey('edit-personnel-$person')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Not ekle veya düzenle'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextFormField>(
                find.byKey(ValueKey('personnel-note-$person')),
              )
              .initialValue,
          'Kapı nöbeti',
        );
        await tester.tap(find.text('Vazgeç'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('2 personel seçildi'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Değişikliklerden vazgeçilsin mi?'), findsOneWidget);
        await tester.tap(find.text('DÜZENLEMEYE DEVAM ET'));
        await tester.pumpAndSettle();
        expect(find.text('2 personel seçildi'), findsOneWidget);
        await tester.tap(find.text('Devam et'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Faaliyete Ekle'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('task-team-confirm')), findsNothing);
        expect(find.text('Arşiv'), findsOneWidget);
        final rows = await db.select(db.faaliyetPersonelAtamaTable).get();
        expect(rows, hasLength(2));
        expect(rows.every((r) => r.faaliyetId == activityId), isTrue);
        expect(rows.map((r) => r.personelId), containsAll([person, second]));
        expect(rows.map((r) => r.gorevTimId), everyElement(team));
        expect(
          rows.singleWhere((r) => r.personelId == person).aciklama,
          'Kapı nöbeti',
        );
        expect(
          rows.singleWhere((r) => r.personelId == second).gorevVeyaIzin,
          DutyOrLeaveType.nobetci,
        );
        expect(
          rows.singleWhere((r) => r.personelId == person).gorevVeyaIzin,
          DutyOrLeaveType.gorevli,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
