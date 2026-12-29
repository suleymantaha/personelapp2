import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/bulk_personnel_import_dialog.dart';
import 'package:personelapp2/features/personnel/presentation/widgets/personnel_form_dialog.dart';
import 'package:personelapp2/features/personnel/services/personnel_backup_service.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

void main() {
  group('PersonnelBackupService Turkish case folding', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('matches Turkish dotted I/İ squad and personnel names without duplicates',
        () async {
      final squadId = await db.into(db.timTable).insert(
            TimTableCompanion.insert(
              timAdi: '1. İHTİYAT TİMİ',
              olusturmaTarihi: '2026-01-01',
            ),
          );
      await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'İSMAİL IŞIK',
              rutbe: 'J.Uzm.Çvş.',
              birlik: '1. Bl.',
              timId: Value(squadId),
              kayitTarihi: '2026-01-01',
            ),
          );

      final backupJson = jsonEncode({
        'version': 1,
        'exportedAt': '2026-02-01T10:00:00.000',
        'squads': [
          {
            'id': 99,
            'timAdi': '1. ihtiyat timi',
            'olusturmaTarihi': '2026-01-01',
          },
        ],
        'personnel': [
          {
            'id': 50,
            'adSoyad': 'İsmail Işık',
            'rutbe': 'J.Uzm.Çvş.',
            'birlik': '1. Bl.',
            'timId': 99,
            'aktif': true,
            'isDemo': false,
            'kayitTarihi': '2026-01-01',
          },
        ],
      });

      final imported = await PersonnelBackupService(db).importBackupJson(backupJson);
      final squads = await db.select(db.timTable).get();
      final people = await db.select(db.personelTable).get();

      expect(imported, 0);
      expect(squads.length, 1);
      expect(people.length, 1);
    });
  });

  group('BulkPersonnelImportDialog form state & squad sync', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'removing first preview item preserves second item field text',
      (tester) async {
        tester.view
          ..physicalSize = const Size(900, 1400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              allSquadsProvider.overrideWith((_) => Stream.value(const [])),
              historicalPersonnelProvider
                  .overrideWith((_) => Stream.value(const [])),
            ],
            child: const MaterialApp(
              locale: Locale('tr'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Scaffold(body: BulkPersonnelImportDialog()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('bulk-personnel-text-field')),
          '1. J.Uzm.Çvş. Ali KAYA\n2. J.Uzm.Çvş. Veli DEMİR',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('bulk-personnel-preview-button')));
        await tester.pumpAndSettle();

        // Expand both cards by tapping their titles
        await tester.ensureVisible(find.text('Ali KAYA'));
        await tester.tap(find.text('Ali KAYA'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Veli DEMİR'));
        await tester.tap(find.text('Veli DEMİR'));
        await tester.pumpAndSettle();

        // Delete the first item (Ali KAYA)
        final removeButtons = find.byIcon(Icons.close_rounded);
        expect(removeButtons, findsNWidgets(2));
        await tester.ensureVisible(removeButtons.first);
        await tester.tap(removeButtons.first);
        await tester.pumpAndSettle();

        // Remaining TextFormField must show Veli DEMİR, NOT stale Ali KAYA!
        final remainingField = tester.widget<TextFormField>(
          find.byKey(const Key('bulk-personnel-name-0')),
        );
        expect(remainingField.initialValue, 'Veli DEMİR');
        final editable = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('bulk-personnel-name-0')),
            matching: find.byType(EditableText),
          ),
        );
        expect(editable.controller.text, 'Veli DEMİR');
      },
    );
  });

  group('PersonnelFormDialog deleted squad guard', () {
    testWidgets('does not crash when editing personnel with deleted squad id',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      const orphanPerson = PersonelTableData(
        id: 1,
        adSoyad: 'Ahmet Yılmaz',
        rutbe: 'J.Uzm.Çvş.',
        birlik: '1. Bl.',
        timId: 999,
        aktif: true,
        isDemo: false,
        kayitTarihi: '2026-01-01',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allSquadsProvider.overrideWith((_) => Stream.value(const [
                  TimTableData(
                    id: 1,
                    timAdi: '1-A Timi',
                    olusturmaTarihi: '2026-01-01',
                  ),
                ])),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: PersonnelFormDialog(personnelToEdit: orphanPerson),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
