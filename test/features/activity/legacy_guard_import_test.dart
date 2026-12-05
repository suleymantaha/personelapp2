import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';

void main() {
  const actor = UserSessionState(username: 'admin', role: UserRole.admin);
  const date = '2026-12-04';
  late AppDatabase db;
  late ActivityRepository repo;
  late ActivityCreateRequest request;
  late int legacy;
  Future<int> card(String name) => db.into(db.gunlukFaaliyetTable).insert(
      GunlukFaaliyetTableCompanion.insert(
          faaliyetAdi: name,
          tarih: date,
          olusturanKullanici: 'admin',
          olusturmaTarihi: date));
  Future<int> row(int id) => db.into(db.faaliyetPersonelAtamaTable).insert(
      FaaliyetPersonelAtamaTableCompanion.insert(
          faaliyetId: id,
          personelId: 1,
          gorevVeyaIzin: 'TTZA NÖB.',
          durum: 'onaylandi',
          gorevTimAdi: const Value('Test'),
          aciklama: const Value('Görev Türü: TTZA NÖB.')));
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = ActivityRepository(db);
    await db.into(db.kullaniciTable).insert(KullaniciTableCompanion.insert(
        kullaniciAdi: actor.username, rol: actor.role.storageValue));
    await db.into(db.personelTable).insert(PersonelTableCompanion.insert(
        adSoyad: 'Test Bir', rutbe: 'Test', birlik: 'Test', kayitTarihi: date));
    legacy = await row(await card('TTZA NÖB.'));
    request = ActivityCreateRequest(
        faaliyetAdi: 'Nöbet',
        tarih: date,
        olusturanKullanici: actor.username,
        personnelAssignments: const [
          PersonnelAssignmentInput(
              personnelId: 1,
              duty: 'TTZA NÖB.',
              note: 'TTZA NÖB.',
              isOutsideTeam: true)
        ]);
  });
  tearDown(() => db.close());
  for (final exists in [true, false]) {
    test('moves reviewed row in place, existing target=$exists', () async {
      final target = exists ? await card('Nöbet') : null;
      final unrelatedEmpty = await card('GARAJ NÖB.');
      final preview = await repo.previewGuardImport([request], actor);
      expect(preview.single.movable, isTrue);
      await repo.saveReviewedGuardImport([request], actor, preview);
      expect(await repo.previewGuardImport([request], actor), isEmpty);
      await repo.saveReviewedGuardImport([request], actor, []);
      final saved = await db.select(db.faaliyetPersonelAtamaTable).getSingle();
      expect([saved.id, saved.aciklama, saved.gorevTimAdi, saved.durum],
          [legacy, 'TTZA NÖB.', 'Test', 'onaylandi']);
      final dest = await (db.select(db.gunlukFaaliyetTable)
            ..where((t) => t.faaliyetAdi.equals('Nöbet')))
          .getSingle();
      expect(saved.faaliyetId, target ?? dest.id);
      final cards = await db.select(db.gunlukFaaliyetTable).get();
      expect(cards.map((card) => card.id),
          unorderedEquals([dest.id, unrelatedEmpty]));
    });
  }
  test('keeps a source card with a remaining assignment', () async {
    final source = await db.select(db.gunlukFaaliyetTable).getSingle();
    final second = await db.into(db.personelTable).insert(
        PersonelTableCompanion.insert(
            adSoyad: 'Test İki',
            rutbe: 'Test',
            birlik: 'Test',
            kayitTarihi: date));
    await db.into(db.faaliyetPersonelAtamaTable).insert(
        FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: source.id,
            personelId: second,
            gorevVeyaIzin: 'TTZA NÖB.',
            durum: 'beklemede'));
    final preview = await repo.previewGuardImport([request], actor);
    await repo.saveReviewedGuardImport([request], actor, preview);
    final remaining = await (db.select(db.faaliyetPersonelAtamaTable)
          ..where((r) => r.faaliyetId.equals(source.id)))
        .getSingle();
    expect(remaining.personelId, second);
  });
  for (final situation in ['note', 'different duty', 'duplicate']) {
    test('protects $situation and rejects stale consent', () async {
      final original = await repo.previewGuardImport([request], actor);
      if (situation == 'duplicate') {
        await row(await card('Nöbet'));
      } else {
        await db.update(db.faaliyetPersonelAtamaTable).write(situation == 'note'
            ? const FaaliyetPersonelAtamaTableCompanion(
                aciklama: Value('Elle yazılmış not'))
            : const FaaliyetPersonelAtamaTableCompanion(
                gorevVeyaIzin: Value('GARAJ NÖB.')));
      }
      final before = await db.select(db.faaliyetPersonelAtamaTable).get();
      await expectLater(
          repo.saveReviewedGuardImport([request], actor, original),
          throwsA(isA<GuardImportChanged>()));
      final review = await repo.previewGuardImport([request], actor);
      expect(review.single.movable, isFalse);
      final result =
          await repo.saveReviewedGuardImport([request], actor, review);
      expect(result.skippedAssignmentCount, 1);
      expect(await db.select(db.faaliyetPersonelAtamaTable).get(), before);
    });
  }
}
