import 'package:drift/drift.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/task_team_history.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/personnel/data/personnel_batch_importer.dart';
import 'package:personelapp2/features/personnel/data/personnel_commander_store.dart';
import 'package:personelapp2/features/personnel/data/personnel_demo_seeder.dart';
import 'package:personelapp2/features/personnel/domain/personnel_import_models.dart';

export 'package:personelapp2/features/personnel/domain/personnel_import_models.dart';

class PersonnelRepository {
  PersonnelRepository(this.db)
      : _commanders = PersonnelCommanderStore(db),
        _importer = PersonnelBatchImporter(db),
        _seeder = PersonnelDemoSeeder(db);

  final AppDatabase db;
  final PersonnelCommanderStore _commanders;
  final PersonnelBatchImporter _importer;
  final PersonnelDemoSeeder _seeder;

  Stream<int?> watchCommanderTeam(String username) =>
      _commanders.watchCommanderTeam(username);

  Future<int?> currentCommanderTeam(String username) =>
      _commanders.currentCommanderTeam(username);

  /// Return all personnel sorted by rank weight (seniority).
  Stream<List<PersonelTableData>> watchAllPersonnelSorted({
    bool includeInactive = false,
    bool includeDemo = false,
  }) {
    final query = db.select(db.personelTable);
    if (!includeInactive) query.where((p) => p.aktif.equals(true));
    if (!includeDemo) query.where((p) => p.isDemo.equals(false));
    return query.watch().map((list) {
      return List<PersonelTableData>.from(list)
        ..sort(
          (a, b) => getRankWeight(a.rutbe).compareTo(getRankWeight(b.rutbe)),
        );
    });
  }

  /// Return personnel belonging to a specific squad sorted by rank.
  Stream<List<PersonelTableData>> watchPersonnelBySquad(int timId) {
    return (db.select(db.personelTable)
          ..where(
            (tbl) =>
                tbl.timId.equals(timId) &
                tbl.aktif.equals(true) &
                tbl.isDemo.equals(false),
          ))
        .watch()
        .map((list) {
      return List<PersonelTableData>.from(list)
        ..sort(
          (a, b) => getRankWeight(a.rutbe).compareTo(getRankWeight(b.rutbe)),
        );
    });
  }

  Future<int> addPersonnel({
    required String adSoyad,
    required String rutbe,
    required String birlik,
    required String kayitTarihi,
    int? timId,
    String? telefon,
  }) async {
    return db.transaction(() async {
      final newId = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: adSoyad,
              rutbe: rutbe,
              birlik: birlik,
              timId: Value(timId),
              telefon: Value(telefon),
              kayitTarihi: kayitTarihi,
            ),
          );

      await db.into(db.timUyelikGecmisiTable).insert(
            TimUyelikGecmisiTableCompanion.insert(
              personelId: newId,
              timId: Value(timId),
              tarih: kayitTarihi,
              islem: timId == null ? 'çıkarıldı' : 'eklendi',
            ),
          );

      return newId;
    });
  }

  Future<PersonnelImportResult> importPersonnelBatch(
    List<PersonnelImportEntry> entries, {
    required String kayitTarihi,
  }) =>
      _importer.importBatch(
        entries,
        kayitTarihi: kayitTarihi,
        updatePersonnel: updatePersonnel,
      );

  Future<bool> updatePersonnel(PersonelTableData data, {String? tarih}) async {
    return db.transaction(() async {
      final oldData = await (db.select(db.personelTable)
            ..where((tbl) => tbl.id.equals(data.id)))
          .getSingleOrNull();

      if (oldData == null) return false;
      final updated = data.copyWith(
        sortOrder:
            Value(oldData.timId == data.timId ? oldData.sortOrder : null),
      );
      final result = await db.update(db.personelTable).replace(updated);

      if (oldData.timId != data.timId) {
        final changeDate =
            tarih ?? DateTime.now().toIso8601String().split('T').first;
        await _recordRegistrationTeamIfMissing(oldData, changeDate);
        final islemStr = data.timId == null ? 'çıkarıldı' : 'eklendi';
        await db.into(db.timUyelikGecmisiTable).insert(
              TimUyelikGecmisiTableCompanion.insert(
                personelId: data.id,
                timId: Value(data.timId),
                tarih: changeDate,
                islem: islemStr,
              ),
            );
      }

      return result;
    });
  }

  Future<void> _recordRegistrationTeamIfMissing(
    PersonelTableData person,
    String changeDate,
  ) async {
    final registrationDay = TaskTeamHistory.validDay(person.kayitTarihi);
    final changeDay = TaskTeamHistory.validDay(changeDate);
    if (!person.aktif ||
        registrationDay == null ||
        changeDay == null ||
        registrationDay.compareTo(changeDay) >= 0) {
      return;
    }
    final existing = await (db.select(db.timUyelikGecmisiTable)
          ..where((event) => event.personelId.equals(person.id))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return;
    await db.into(db.timUyelikGecmisiTable).insert(
          TimUyelikGecmisiTableCompanion.insert(
            personelId: person.id,
            timId: Value(person.timId),
            tarih: registrationDay,
            islem: person.timId == null ? 'çıkarıldı' : 'eklendi',
          ),
        );
  }

  /// Remembers the phone selected for a personnel record so future
  /// TEMGÜNDRAP forms can suggest it automatically.
  Future<int> updatePersonnelPhone(int personnelId, String phone) {
    return (db.update(db.personelTable)
          ..where((table) => table.id.equals(personnelId)))
        .write(PersonelTableCompanion(telefon: Value(phone.trim())));
  }

  /// Updates multiple personnel phone numbers atomically in a single
  /// transaction and returns the number of updated rows.
  Future<int> updatePersonnelPhonesBatch(Map<int, String> updates) async {
    if (updates.isEmpty) return 0;
    return db.transaction(() async {
      var updated = 0;
      for (final entry in updates.entries) {
        final phone = entry.value.trim();
        if (phone.isEmpty) continue;
        updated += await (db.update(db.personelTable)
              ..where((table) => table.id.equals(entry.key)))
            .write(PersonelTableCompanion(telefon: Value(phone)));
      }
      return updated;
    });
  }

  Future<int> deletePersonnel(int id, {String? tarih}) async {
    return db.transaction(() async {
      final p = await (db.select(db.personelTable)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingleOrNull();

      if (p == null || !p.aktif) return 0;
      if (p.timId != null) {
        final changeDate =
            tarih ?? DateTime.now().toIso8601String().split('T').first;
        await _recordRegistrationTeamIfMissing(p, changeDate);
        await db.into(db.timUyelikGecmisiTable).insert(
              TimUyelikGecmisiTableCompanion.insert(
                personelId: id,
                timId: Value(p.timId),
                tarih: changeDate,
                islem: 'çıkarıldı',
              ),
            );
      }

      return (db.update(db.personelTable)..where((p) => p.id.equals(id)))
          .write(const PersonelTableCompanion(aktif: Value(false)));
    });
  }

  /// History Log Operations
  Stream<List<TimUyelikGecmisiTableData>> watchAllHistory() {
    return (db.select(db.timUyelikGecmisiTable)
          ..orderBy([
            (tbl) => OrderingTerm(expression: tbl.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<void> ensureDefaultSquads() => db.ensureSeeded();

  /// Squad operations
  Stream<List<TimTableData>> watchAllSquads() async* {
    await ensureDefaultSquads();
    yield* db.select(db.timTable).watch();
  }

  Future<int> addSquad({
    required String timAdi,
    required String olusturmaTarihi,
    int? timKomutaniId,
  }) {
    return db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: timAdi,
            olusturmaTarihi: olusturmaTarihi,
            timKomutaniId: Value(timKomutaniId),
          ),
        );
  }

  Future<int> addSquadWithCommander({
    required String timAdi,
    required String olusturmaTarihi,
    required String komutanKullaniciAdi,
  }) =>
      _commanders.addSquadWithCommander(
        timAdi: timAdi,
        olusturmaTarihi: olusturmaTarihi,
        komutanKullaniciAdi: komutanKullaniciAdi,
      );

  Future<int> createUserAccount({
    required String kullaniciAdi,
    required String rol,
    int? timId,
  }) =>
      _commanders.createUserAccount(
        kullaniciAdi: kullaniciAdi,
        rol: rol,
        timId: timId,
      );

  Future<int> updateUserPassword({
    required String kullaniciAdi,
    required String newPassword,
  }) =>
      _commanders.updateUserPassword(
        kullaniciAdi: kullaniciAdi,
        newPassword: newPassword,
      );

  Stream<List<KullaniciTableData>> watchAllCommanders() =>
      _commanders.watchAllCommanders();

  Future<void> assignCommanderToSquad({
    required int userId,
    required int? timId,
  }) =>
      _commanders.assignCommanderToSquad(userId: userId, timId: timId);

  Future<int> deleteSquad(int id) {
    return db.transaction(() async {
      await (db.update(db.timUyelikGecmisiTable)
            ..where((tbl) => tbl.timId.equals(id)))
          .write(const TimUyelikGecmisiTableCompanion(timId: Value(null)));
      return (db.delete(db.timTable)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

  Future<void> assignPersonnelAsCommander({
    required String kullaniciAdi,
    required int timId,
    required int personnelId,
  }) =>
      _commanders.assignPersonnelAsCommander(
        kullaniciAdi: kullaniciAdi,
        timId: timId,
        personnelId: personnelId,
        updatePersonnel: updatePersonnel,
      );

  Future<int> seedTestPersonnelPerSquad({int countPerSquad = 10}) =>
      _seeder.seedTestPersonnelPerSquad(countPerSquad: countPerSquad);

  Future<int> deleteAllPersonnel() => _seeder.deleteAllDemoPersonnel();
}
