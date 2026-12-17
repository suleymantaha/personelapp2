import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/password_hasher.dart';
import 'package:personelapp2/core/utils/password_policy.dart';
import 'package:personelapp2/features/personnel/data/personnel_batch_importer.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class PersonnelCommanderStore {
  const PersonnelCommanderStore(this.db);

  final AppDatabase db;

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  Stream<int?> watchCommanderTeam(String username) {
    final query = db.select(db.kullaniciTable).join([
      innerJoin(
          db.timTable,
          (db.timTable.id.equalsExp(db.kullaniciTable.timId) |
                  db.kullaniciTable.timId.isNull()) &
              db.timTable.timKomutaniId.equalsExp(db.kullaniciTable.id)),
    ])
      ..where(db.kullaniciTable.kullaniciAdi.equals(username) &
          db.kullaniciTable.rol.equals('tim_komutani'));
    return query.watch().map((rows) =>
        rows.length != 1 ? null : rows.single.readTable(db.timTable).id);
  }

  Future<int?> currentCommanderTeam(String username) async {
    final query = db.select(db.kullaniciTable).join([
      innerJoin(
          db.timTable,
          (db.timTable.id.equalsExp(db.kullaniciTable.timId) |
                  db.kullaniciTable.timId.isNull()) &
              db.timTable.timKomutaniId.equalsExp(db.kullaniciTable.id)),
    ])
      ..where(db.kullaniciTable.kullaniciAdi.equals(username) &
          db.kullaniciTable.rol.equals('tim_komutani'));
    final rows = await query.get();
    return rows.length != 1 ? null : rows.single.readTable(db.timTable).id;
  }

  Future<int> addSquadWithCommander({
    required String timAdi,
    required String olusturmaTarihi,
    required String komutanKullaniciAdi,
  }) async {
    return db.transaction(() async {
      final userId = await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
              kullaniciAdi: komutanKullaniciAdi,
              sifre: const Value(''),
              rol: 'tim_komutani',
            ),
          );

      final teamId = await db.into(db.timTable).insert(
            TimTableCompanion.insert(
              timAdi: timAdi,
              olusturmaTarihi: olusturmaTarihi,
              timKomutaniId: Value(userId),
            ),
          );
      await (db.update(db.kullaniciTable)..where((u) => u.id.equals(userId)))
          .write(KullaniciTableCompanion(timId: Value(teamId)));
      return teamId;
    });
  }

  Future<int> createUserAccount({
    required String kullaniciAdi,
    required String rol,
    int? timId,
  }) {
    return db.into(db.kullaniciTable).insert(
          KullaniciTableCompanion.insert(
            kullaniciAdi: kullaniciAdi,
            sifre: const Value(''),
            rol: rol,
            timId: Value(timId),
          ),
        );
  }

  Future<int> updateUserPassword({
    required String kullaniciAdi,
    required String newPassword,
  }) async {
    PasswordPolicy.requireValid(newPassword);
    final hashedPassword = await PasswordHasher.hashPassword(newPassword);
    return (db.update(db.kullaniciTable)
          ..where((tbl) => tbl.kullaniciAdi.equals(kullaniciAdi)))
        .write(KullaniciTableCompanion(sifre: Value(hashedPassword)));
  }

  Stream<List<KullaniciTableData>> watchAllCommanders() {
    return (db.select(db.kullaniciTable)
          ..where((tbl) => tbl.rol.equals('tim_komutani')))
        .watch();
  }

  Future<void> assignCommanderToSquad({
    required int userId,
    required int? timId,
  }) async {
    await db.transaction(() async {
      final user = await (db.select(db.kullaniciTable)
            ..where((table) => table.id.equals(userId)))
          .getSingleOrNull();
      if (user == null || user.rol != 'tim_komutani') {
        throw ArgumentError(_l10n.personnelCommanderAccountNotFoundError);
      }
      final target = timId == null
          ? null
          : await (db.select(db.timTable)
                ..where((table) => table.id.equals(timId)))
              .getSingleOrNull();
      if (timId != null && target == null) {
        throw ArgumentError(_l10n.personnelOrderSquadNotFoundError);
      }
      await (db.update(db.timTable)
            ..where((table) => table.timKomutaniId.equals(userId)))
          .write(const TimTableCompanion(timKomutaniId: Value(null)));
      final previousId = target?.timKomutaniId;
      if (previousId != null && previousId != userId) {
        await (db.update(db.kullaniciTable)
              ..where(
                (table) =>
                    table.id.equals(previousId) & table.timId.equals(timId!),
              ))
            .write(const KullaniciTableCompanion(timId: Value(null)));
      }
      await (db.update(db.kullaniciTable)
            ..where((table) => table.id.equals(userId)))
          .write(KullaniciTableCompanion(timId: Value(timId)));
      if (timId != null) {
        await (db.update(db.timTable)..where((table) => table.id.equals(timId)))
            .write(TimTableCompanion(timKomutaniId: Value(userId)));
      }
    });
  }

  Future<void> assignPersonnelAsCommander({
    required String kullaniciAdi,
    required int timId,
    required int personnelId,
    required UpdatePersonnelCallback updatePersonnel,
  }) async {
    await db.transaction(() async {
      final person = await (db.select(db.personelTable)
            ..where((p) => p.id.equals(personnelId)))
          .getSingleOrNull();
      if (person == null || !person.aktif || person.isDemo) {
        throw ArgumentError(_l10n.personnelActiveRealRequiredError);
      }
      await updatePersonnel(person.copyWith(timId: Value(timId)));

      final existingUser = await (db.select(db.kullaniciTable)
            ..where((tbl) => tbl.kullaniciAdi.equals(kullaniciAdi)))
          .getSingleOrNull();

      int userId;
      if (existingUser != null) {
        if (existingUser.rol == 'yönetici') {
          throw StateError(
            'Cannot demote administrator account to team commander',
          );
        }
        userId = existingUser.id;
        await (db.update(db.kullaniciTable)
              ..where((tbl) => tbl.id.equals(userId)))
            .write(
          KullaniciTableCompanion(
            rol: const Value('tim_komutani'),
            timId: Value(timId),
          ),
        );
      } else {
        userId = await db.into(db.kullaniciTable).insert(
              KullaniciTableCompanion.insert(
                kullaniciAdi: kullaniciAdi,
                sifre: const Value(''),
                rol: 'tim_komutani',
                timId: Value(timId),
              ),
            );
      }

      await assignCommanderToSquad(userId: userId, timId: timId);
    });
  }
}
