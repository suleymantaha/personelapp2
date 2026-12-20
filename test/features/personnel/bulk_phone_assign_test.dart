import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_models.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_service.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/bulk_phone_assign_dialog.dart';
import 'package:personelapp2/features/personnel/services/bulk_phone_source_loader.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class _FakeBulkPhoneSourceLoader implements BulkPhoneSourceLoader {
  const _FakeBulkPhoneSourceLoader({this.fileEntries, this.contactEntries});

  final List<BulkPhoneSourceEntry>? fileEntries;
  final List<BulkPhoneSourceEntry>? contactEntries;

  @override
  Future<List<BulkPhoneSourceEntry>?> pickFromFile() async => fileEntries;

  @override
  Future<List<BulkPhoneSourceEntry>?> loadFromContacts() async =>
      contactEntries;
}

PersonelTableData _person({
  required int id,
  required String name,
  String rank = 'Uzm.Çvş.',
  String unit = '1. Tim',
  String? phone,
}) {
  return PersonelTableData(
    id: id,
    adSoyad: name,
    rutbe: rank,
    birlik: unit,
    telefon: phone,
    aktif: true,
    isDemo: false,
    kayitTarihi: '2026-01-01',
  );
}

void main() {
  group('BulkPhoneAssignService.parseText & parseTableRows', () {
    test('parses tab, dash, semicolon, rank prefix and reversed phone lines', () {
      const input = '''
Ad Soyad\tTelefon
Ahmet Yılmaz\t0532 111 22 33
J.Asb.Üçvş. Mehmet Kaya - +90 555 444 33 22
05331234567 ; Ali Demir
Veli Öztürk 12345
''';
      final entries = BulkPhoneAssignService.parseText(input);
      expect(entries, hasLength(4));
      expect(entries[0].rawName, 'Ahmet Yılmaz');
      expect(entries[0].rawPhone, '0532 111 22 33');
      expect(entries[1].rawName, 'J.Asb.Üçvş. Mehmet Kaya');
      expect(entries[1].rawPhone, '+90 555 444 33 22');
      expect(entries[2].rawName, 'Ali Demir');
      expect(entries[2].rawPhone, '05331234567');
      expect(entries[3].rawName, 'Veli Öztürk 12345');
      expect(entries[3].rawPhone, '');
    });

    test('parses xlsx bytes with header column detection', () {
      final excel = Excel.createExcel();
      final sheet = excel[excel.getDefaultSheet()!];
      sheet.appendRow([
        TextCellValue('Sıra'),
        TextCellValue('Telefon'),
        TextCellValue('Ad Soyad'),
      ]);
      sheet.appendRow([
        TextCellValue('1'),
        TextCellValue('05429876543'),
        TextCellValue('Ayşe Kara'),
      ]);
      final encoded = excel.encode()!;
      final entries = DeviceBulkPhoneSourceLoader.parseXlsxBytes(
        Uint8List.fromList(encoded),
      );
      expect(entries, hasLength(1));
      expect(entries.single.rawName, 'Ayşe Kara');
      expect(entries.single.rawPhone, '05429876543');
    });
  });

  group('BulkPhoneAssignService.matchEntries', () {
    final personnel = [
      _person(id: 1, name: 'Ahmet Yılmaz'),
      _person(id: 2, name: 'Mehmet Kaya', phone: '555 444 33 22'),
      _person(id: 3, name: 'Ali Demir', phone: '532 000 00 00'),
      _person(id: 4, name: 'Hasan Çelik', unit: '1. Tim'),
      _person(id: 5, name: 'Hasan Çelik', unit: '2. Tim'),
    ];

    test('classifies matched, alreadySame, conflict, ambiguous, unmatched, invalid', () {
      final entries = const [
        BulkPhoneSourceEntry(rawName: 'AHMET YILMAZ', rawPhone: '05321112233'),
        BulkPhoneSourceEntry(
          rawName: 'J.Asb.Üçvş. Mehmet Kaya',
          rawPhone: '+90 555 444 33 22',
        ),
        BulkPhoneSourceEntry(rawName: 'Demir Ali', rawPhone: '0533 999 88 77'),
        BulkPhoneSourceEntry(rawName: 'Hasan Celik', rawPhone: '05351112233'),
        BulkPhoneSourceEntry(rawName: 'Olmayan Kişi', rawPhone: '05361112233'),
        BulkPhoneSourceEntry(rawName: 'Ahmet Yılmaz', rawPhone: '444 0 444'),
      ];

      final rows = BulkPhoneAssignService.matchEntries(entries, personnel);
      expect(rows[0].status, BulkPhoneRowStatus.matched);
      expect(rows[0].formattedPhone, '532 111 22 33');
      expect(rows[0].selected, isTrue);

      expect(rows[1].status, BulkPhoneRowStatus.alreadySame);
      expect(rows[1].selected, isFalse);

      expect(rows[2].status, BulkPhoneRowStatus.conflict);
      expect(rows[2].selected, isFalse);

      expect(rows[3].status, BulkPhoneRowStatus.ambiguous);
      expect(rows[3].candidates, hasLength(2));
      expect(rows[3].selected, isFalse);

      expect(rows[4].status, BulkPhoneRowStatus.unmatched);
      expect(rows[4].selected, isFalse);

      expect(rows[5].status, BulkPhoneRowStatus.invalidPhone);
      expect(rows[5].selected, isFalse);

      final updates = BulkPhoneAssignService.buildUpdatesMap(rows);
      expect(updates, {1: '532 111 22 33'});
    });

    test('selects conflict rows when overwriteExisting is true', () {
      const entries = [
        BulkPhoneSourceEntry(rawName: 'Ali Demir', rawPhone: '05339998877'),
      ];
      final rows = BulkPhoneAssignService.matchEntries(
        entries,
        personnel,
        overwriteExisting: true,
      );
      expect(rows.single.status, BulkPhoneRowStatus.conflict);
      expect(rows.single.selected, isTrue);
    });
  });

  group('PersonnelRepository & BulkPhoneAssignDialog', () {
    late AppDatabase db;
    late PersonnelRepository repo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeeded();
      repo = PersonnelRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('updatePersonnelPhonesBatch updates records atomically', () async {
      final id1 = await repo.addPersonnel(
        adSoyad: 'Ahmet Yılmaz',
        rutbe: 'Uzm.Çvş.',
        birlik: '1. Tim',
        kayitTarihi: '2026-01-01',
      );
      final id2 = await repo.addPersonnel(
        adSoyad: 'Mehmet Kaya',
        rutbe: 'Uzm.Çvş.',
        birlik: '1. Tim',
        kayitTarihi: '2026-01-01',
      );

      final updated = await repo.updatePersonnelPhonesBatch({
        id1: '532 111 22 33',
        id2: '555 444 33 22',
      });
      expect(updated, 2);

      final rows = await db.select(db.personelTable).get();
      expect(
        rows.firstWhere((r) => r.id == id1).telefon,
        '532 111 22 33',
      );
      expect(
        rows.firstWhere((r) => r.id == id2).telefon,
        '555 444 33 22',
      );
    });

    testWidgets('BulkPhoneAssignDialog parses, previews and saves phone numbers', (tester) async {
      final id1 = await repo.addPersonnel(
        adSoyad: 'Ahmet Yılmaz',
        rutbe: 'Uzm.Çvş.',
        birlik: '1. Tim',
        kayitTarihi: '2026-01-01',
      );
      final personList = await db.select(db.personelTable).get();
      BulkPhoneApplyResult? result;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            personnelRepositoryProvider.overrideWithValue(repo),
            allPersonnelProvider.overrideWith((ref) => Stream.value(personList)),
          ],
          child: MaterialApp(
            locale: const Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showBulkPhoneAssignDialog(
                      context,
                      sourceLoader: const _FakeBulkPhoneSourceLoader(),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('bulk-phone-text-input')),
        'Ahmet Yilmaz - 0532 111 22 33',
      );
      await tester.tap(find.byKey(const Key('bulk-phone-preview-button')));
      await tester.pumpAndSettle();

      expect(find.text('532 111 22 33'), findsOneWidget);
      await tester.tap(find.byKey(const Key('bulk-phone-apply-button')));
      await tester.pumpAndSettle();

      expect(result?.updatedCount, 1);
      final stored = await (db.select(db.personelTable)
            ..where((t) => t.id.equals(id1)))
          .getSingle();
      expect(stored.telefon, '532 111 22 33');
    });

    testWidgets('BulkPhoneAssignDialog loads entries from contacts source', (tester) async {
      await repo.addPersonnel(
        adSoyad: 'Ali Demir',
        rutbe: 'Uzm.Çvş.',
        birlik: '1. Tim',
        kayitTarihi: '2026-01-01',
      );
      final personList = await db.select(db.personelTable).get();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            personnelRepositoryProvider.overrideWithValue(repo),
            allPersonnelProvider.overrideWith((ref) => Stream.value(personList)),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: BulkPhoneAssignDialog(
                sourceLoader: _FakeBulkPhoneSourceLoader(
                  contactEntries: [
                    BulkPhoneSourceEntry(
                      rawName: 'Ali Demir',
                      rawPhone: '+90 533 777 88 99',
                    ),
                    BulkPhoneSourceEntry(
                      rawName: 'Kişisel Arkadaş',
                      rawPhone: '0530 111 22 33',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('bulk-phone-from-contacts')));
      await tester.pumpAndSettle();

      expect(find.text('533 777 88 99'), findsOneWidget);
      expect(find.text('Kişisel Arkadaş'), findsNothing);
    });

    testWidgets('BulkPhoneAssignDialog loads entries from file source', (tester) async {
      await repo.addPersonnel(
        adSoyad: 'Ayşe Kara',
        rutbe: 'Uzm.Çvş.',
        birlik: '1. Tim',
        kayitTarihi: '2026-01-01',
      );
      final personList = await db.select(db.personelTable).get();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            personnelRepositoryProvider.overrideWithValue(repo),
            allPersonnelProvider.overrideWith((ref) => Stream.value(personList)),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: BulkPhoneAssignDialog(
                sourceLoader: _FakeBulkPhoneSourceLoader(
                  fileEntries: [
                    BulkPhoneSourceEntry(
                      rawName: 'Ayşe Kara',
                      rawPhone: '0542 987 65 43',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('bulk-phone-pick-file')));
      await tester.pumpAndSettle();

      expect(find.text('542 987 65 43'), findsOneWidget);
    });
  });
}
