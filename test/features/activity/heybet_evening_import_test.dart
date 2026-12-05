import 'package:drift/native.dart';
import 'package:personelapp2/features/activity/domain/ocr/roster_ocr_name_extractor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import '../../support/task_team_history_fixture.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';

void main() {
  test('repeated Heybet lists route each person by source date and shift',
      () async {
    const raw = r'''
04.12.2026\
HEYBET İSİM LİSTESİ (SABAH)\
1-) J.ASB.KD.ÜÇVŞ. Ali Bir
2-) J.UZM.ÇVŞ. Ali İki
HEYBET İSİM LİSTESİ (AKŞAM)
1-) J.UZM.ÇVŞ. Ali Üç
04.12.2026
HEYBET İSİM LİSTESİ ( AKŞAM)
1-) UZM.J.VII.KAD.ÇVŞ. Ali Dört
04.12.2026
HEYBET İSİM LİSTESİ (SABAH)
1-) J.ÜTĞM. Ali Beş
2-) J.UZM.ÇVŞ. Ali Altı
03.12.2026
Heybet İsim Listesi (AKŞAM)
1\) - J. Ütğm. Ali Yedi
2\) - Uzm. J.VII Kad. Çvş. Ali Sekiz
3\) - J. Uzm. Çvş. Ali Dokuz
4\) - J. Uzm. Çvş Ali On
04.12.2026
HEYBET İSİM LİSTESİ (SABAH)
1-) J.Sağ.Asb.Çvş.Ali Onbir
04.12.2026
HEYBET İSİM LİSTESİ (SABAH)
1-) J.Ütğm.Ali Oniki
2-) Uzm.J.VII.Kad.Çvş. Ali Onüç
3-) J.Uzm.Çvş. Ali Ondört
''';
    var id = 0;
    final draft = await BulkActivityImportDraft.fromRawText(raw,
        matchBlocks: (blocks) async => [
              for (final b in blocks)
                b.copyWith(personnelList: [
                  for (final p in b.personnelList)
                    p.copyWith(matchedPersonnelId: ++id),
                ]),
            ]);
    expect(draft.hasBlockingIssues, isFalse);
    expect(draft.blocks.expand((b) => b.personnelList).map((p) => p.rawName),
        everyElement(startsWith('Ali ')));
    final cards = draft.toPreparation().requests;
    final idsByName = {
      for (final block in draft.blocks)
        for (final p in block.personnelList) p.rawName: p.matchedPersonnelId!,
    };
    final fromImage = await BulkActivityImportDraft.fromRawText(
        RosterOcrNameExtractor.extract(raw).toBulkImportText(),
        matchBlocks: (blocks) async => [
              for (final b in blocks)
                b.copyWith(personnelList: [
                  for (final p in b.personnelList)
                    p.copyWith(matchedPersonnelId: idsByName[p.rawName]!),
                ]),
            ]);
    final imageCards = BulkActivityImportPreparer.prepare(fromImage.blocks,
            isImageImport: true)
        .requests;
    expect({
      for (final c in imageCards)
        (c.tarih, c.faaliyetAdi):
            c.personnelAssignments.map((a) => a.personnelId).toSet()
    }, {
      for (final c in cards)
        (c.tarih, c.faaliyetAdi):
            c.personnelAssignments.map((a) => a.personnelId).toSet()
    });
    expect({
      for (final c in cards)
        '${c.tarih} ${c.faaliyetAdi}':
            c.personnelAssignments.map((a) => a.personnelId).toList()
    }, {
      '2026-12-04 HEYBET': [1, 2, 5, 6, 11, 12, 13, 14],
      '2026-12-04 Heybet Akşam': [3, 4],
      '2026-12-03 Heybet Akşam': [7, 8, 9, 10],
    });
    expect(cards.expand((c) => c.personnelAssignments).map((a) => a.duty),
        everyElement('HEYBET'));
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const actor = UserSessionState(username: 'admin', role: UserRole.admin);
    await db.into(db.kullaniciTable).insert(KullaniciTableCompanion.insert(
        kullaniciAdi: actor.username, rol: actor.role.storageValue));
    for (final person in draft.blocks.expand((b) => b.personnelList)) {
      await db.into(db.personelTable).insert(PersonelTableCompanion.insert(
          adSoyad: person.rawName,
          rutbe: person.rawRank,
          birlik: 'Test',
          kayitTarihi: '2026-12-01'));
    }
    await seedTaskTeamHistory(db);
    final repo = ActivityRepository(db);
    await repo.createActivitiesWithAssignments(cards, actor: actor);
    await repo.createActivitiesWithAssignments(cards, actor: actor);
    final saved = await db.select(db.gunlukFaaliyetTable).get();
    final assignments = await db.select(db.faaliyetPersonelAtamaTable).get();
    expect(saved, hasLength(3));
    expect(assignments, hasLength(14));
    for (final c in cards) {
      final row = saved.singleWhere(
          (v) => v.faaliyetAdi == c.faaliyetAdi && v.tarih == c.tarih);
      expect(
          assignments
              .where((a) => a.faaliyetId == row.id)
              .map((a) => a.personelId),
          unorderedEquals(c.personnelAssignments.map((a) => a.personnelId)));
    }
  });
}
