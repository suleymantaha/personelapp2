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
  test('mixed image roster creates one card and keeps each row duty', () async {
    final image = RosterOcrNameExtractor.extract('''
05.12.2026 NÖBET LİSTESİ
1. Ali DENEME
2. Veli ÖRNEK HAZIR KITA
3. Deniz TEST GÜLÜŞKÜR
GARAJ NÖB.
4. Ece DENEME
''');
    final parsed = BulkTextParser.parse(image.toBulkImportText());
    expect(parsed.hasBlockingIssues, isFalse);
    final names = ['Ali DENEME', 'Veli ÖRNEK', 'Deniz TEST', 'Ece DENEME'];
    final blocks = parsed.blocks.map((block) => block.copyWith(
          personnelList: block.personnelList.map((person) {
            expect(names, contains(person.rawName));
            return person.copyWith(
                matchedPersonnelId: names.indexOf(person.rawName) + 1);
          }).toList(),
        ));
    final card = BulkActivityImportPreparer.prepare(blocks, isImageImport: true)
        .requests
        .single;
    expect(card.faaliyetAdi, 'Nöbet');
    expect(card.tarih, '2026-12-05');
    expect({
      for (final item in card.personnelAssignments) item.personnelId: item.duty
    }, {
      1: 'HEYBET',
      2: 'HAZIR KITA',
      3: 'GÜLÜŞKÜR',
      4: 'GARAJ NÖB.'
    });
    expect(card.personnelAssignments.map((item) => item.note),
        [null, null, null, 'GARAJ NÖB.']);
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
          kayitTarihi: card.tarih));
    }
    await seedTaskTeamHistory(db);
    final repo = ActivityRepository(db);
    await repo.createActivitiesWithAssignments([card], actor: actor);
    expect((await db.select(db.gunlukFaaliyetTable).getSingle()).faaliyetAdi,
        'Nöbet');
    final rows = await db.select(db.faaliyetPersonelAtamaTable).get();
    expect({
      for (final row in rows) row.personelId: row.gorevVeyaIzin
    }, {
      for (final item in card.personnelAssignments) item.personnelId: item.duty
    });
    expect({for (final row in rows) row.personelId: row.aciklama},
        {1: null, 2: null, 3: null, 4: 'GARAJ NÖB.'});
  });
}
