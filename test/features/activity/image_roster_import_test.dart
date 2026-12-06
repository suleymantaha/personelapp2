import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';
import 'package:personelapp2/features/activity/domain/ocr/roster_ocr_name_extractor.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import '../../support/task_team_history_fixture.dart';

void main() {
  test(
      'image roster groups only guard duties under Nöbet and keeps separate cards for other duties',
      () async {
    final image = RosterOcrNameExtractor.extract('''
05.12.2026 NÖBET LİSTESİ
1. Ali DENEME
2. Veli ÖRNEK HAZIR KITA
3. Deniz TEST GÜLÜŞKÜR
GARAJ NÖB.
4. Ece DENEME
TTZA NÖB.
5. Mert KAYA
NÖBETÇİ SUBAY
6. Recai ÖRNEK
''');
    final parsed = BulkTextParser.parse(image.toBulkImportText());
    expect(parsed.hasBlockingIssues, isFalse);
    const names = [
      'Ali DENEME',
      'Veli ÖRNEK',
      'Deniz TEST',
      'Ece DENEME',
      'Mert KAYA',
      'Recai ÖRNEK',
    ];
    final blocks = parsed.blocks.map((block) => block.copyWith(
          personnelList: block.personnelList.map((person) {
            expect(names, contains(person.rawName));
            return person.copyWith(
                matchedPersonnelId: names.indexOf(person.rawName) + 1);
          }).toList(),
        ));
    final cards =
        BulkActivityImportPreparer.prepare(blocks, isImageImport: true)
            .requests;
    expect(
      {
        for (final card in cards)
          card.faaliyetAdi: {
            for (final item in card.personnelAssignments)
              item.personnelId: (duty: item.duty, note: item.note),
          },
      },
      {
        'HEYBET': {
          1: (duty: 'HEYBET', note: null),
        },
        'HAZIR KITA': {
          2: (duty: 'HAZIR KITA', note: null),
        },
        'GÜLÜŞKÜR': {
          3: (duty: 'GÜLÜŞKÜR', note: null),
        },
        'Nöbet': {
          4: (duty: 'GARAJ NÖB.', note: 'GARAJ NÖB.'),
          5: (duty: 'TTZA NÖB.', note: 'TTZA NÖB.'),
          6: (duty: 'NÖB. SB.', note: 'NÖB. SB.'),
        },
      },
    );

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const actor = UserSessionState(username: 'admin', role: UserRole.admin);
    await db.into(db.kullaniciTable).insert(KullaniciTableCompanion.insert(
        kullaniciAdi: actor.username, rol: UserRole.admin.storageValue));
    for (final name in names) {
      await db.into(db.personelTable).insert(PersonelTableCompanion.insert(
          adSoyad: name,
          rutbe: 'Test',
          birlik: 'Test',
          kayitTarihi: '2026-12-05'));
    }
    await seedTaskTeamHistory(db);
    final repo = ActivityRepository(db);
    await repo.createActivitiesWithAssignments(cards, actor: actor);
    final savedCards = await db.select(db.gunlukFaaliyetTable).get();
    expect(
      savedCards.map((c) => c.faaliyetAdi),
      unorderedEquals(['HEYBET', 'HAZIR KITA', 'GÜLÜŞKÜR', 'Nöbet']),
    );
    final rows = await db.select(db.faaliyetPersonelAtamaTable).get();
    expect(
      {for (final row in rows) row.personelId: row.gorevVeyaIzin},
      {
        1: 'HEYBET',
        2: 'HAZIR KITA',
        3: 'GÜLÜŞKÜR',
        4: 'GARAJ NÖB.',
        5: 'TTZA NÖB.',
        6: 'NÖB. SB.',
      },
    );
    expect(
      {for (final row in rows) row.personelId: row.aciklama},
      {
        1: null,
        2: null,
        3: null,
        4: 'GARAJ NÖB.',
        5: 'TTZA NÖB.',
        6: 'NÖB. SB.',
      },
    );
  });

  test('editing an image block duty to METİ or GÖREVLİ keeps its own card name',
      () async {
    final draft = await BulkActivityImportDraft.fromRawText(
      '''
05.12.2026 METİ İsim Listesi
1. Ali DENEME

05.12.2026 GÖREVLİ İsim Listesi
2. Veli ÖRNEK
''',
      matchBlocks: (blocks) async => [
        blocks[0].copyWith(personnelList: [
          blocks[0].personnelList.single.copyWith(matchedPersonnelId: 1),
        ]),
        blocks[1].copyWith(personnelList: [
          blocks[1].personnelList.single.copyWith(matchedPersonnelId: 2),
        ]),
      ],
    );
    final cards =
        BulkActivityImportPreparer.prepare(draft.blocks, isImageImport: true)
            .requests;
    expect(
      cards.map((c) => c.faaliyetAdi),
      ['METİ', 'GÖREVLİ'],
    );
  });
}
