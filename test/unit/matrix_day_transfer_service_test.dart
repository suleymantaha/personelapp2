import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/matrix/data/matrix_repository.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';

void main() {
  const admin = UserSessionState(username: 'admin', role: UserRole.admin);
  const commander = UserSessionState(
    username: 'tim1',
    role: UserRole.teamCommander,
    timId: 1,
  );

  late AppDatabase db;
  late ActivityRepository actRepo;
  late MatrixRepository matrixRepo;
  late PersonelTableData person;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO kullanici_table (kullanici_adi, sifre, rol) VALUES ('admin', 'h', 'yönetici')",
    );
    await db.customStatement(
      "INSERT INTO kullanici_table (kullanici_adi, sifre, rol) VALUES ('tim1', 'h', 'tim_komutani')",
    );
    actRepo = ActivityRepository(db);
    matrixRepo = MatrixRepository(db);
    final pId = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Mehmet Demir',
            rutbe: 'UZMAN',
            birlik: 'Birlik',
            kayitTarihi: '2026-12-01',
          ),
        );
    person = await (db.select(db.personelTable)..where((t) => t.id.equals(pId)))
        .getSingle();
  });

  tearDown(() async => db.close());

  test('transferEntry copies and moves safely without losing source on conflict',
      () async {
    await MatrixDayTransferService.assignToDate(
      repo: actRepo,
      person: person,
      targetDate: DateTime(2026, 12, 10),
      duty: 'GÖREVLİ',
      newActivityName: 'HEYBET',
      session: admin,
    );
    final initial = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    final srcEntry = initial[person.id]![10]!.entries.single;

    final copyRes = await MatrixDayTransferService.transferEntry(
      repo: actRepo,
      person: person,
      sourceEntry: srcEntry,
      targetDate: DateTime(2026, 12, 12),
      move: false,
      session: admin,
    );
    expect(copyRes.isSuccess, isTrue);

    var afterCopy = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    expect(afterCopy[person.id]?[10], isNotNull);
    expect(afterCopy[person.id]?[12], isNotNull);

    // Move to already-occupied day 12 -> conflict, day 10 MUST remain intact
    final conflictMove = await MatrixDayTransferService.transferEntry(
      repo: actRepo,
      person: person,
      sourceEntry: srcEntry,
      targetDate: DateTime(2026, 12, 12),
      move: true,
      session: admin,
    );
    expect(conflictMove.outcome, MatrixAssignOutcome.conflict);
    afterCopy = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    expect(afterCopy[person.id]?[10], isNotNull);

    // Move day 10 -> day 14 -> succeeds and removes day 10
    final okMove = await MatrixDayTransferService.transferEntry(
      repo: actRepo,
      person: person,
      sourceEntry: srcEntry,
      targetDate: DateTime(2026, 12, 14),
      move: true,
      session: admin,
    );
    expect(okMove.isSuccess, isTrue);
    final afterMove = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    expect(afterMove[person.id]?[10], isNull);
    expect(afterMove[person.id]?[14], isNotNull);
  });

  test('batchAssign skips conflicts and batchRemove deletes selected days',
      () async {
    await MatrixDayTransferService.assignToDate(
      repo: actRepo,
      person: person,
      targetDate: DateTime(2026, 12, 5),
      duty: 'İZİN',
      newActivityName: 'İZİN / RAPOR',
      session: admin,
    );

    final batchAdd = await MatrixDayTransferService.batchAssign(
      repo: actRepo,
      person: person,
      targetDates: [
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 6),
        DateTime(2026, 12, 7),
      ],
      duty: 'GÖREVLİ',
      fallbackActivityName: 'HEYBET',
      session: admin,
    );
    expect(batchAdd.succeeded, 2);
    expect(batchAdd.conflicts, 1);
    expect(batchAdd.conflictDays, [5]);

    final map = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    final entries = [
      ...map[person.id]![6]!.entries,
      ...map[person.id]![7]!.entries,
      ...map[person.id]![7]!.entries, // duplicate should be deduped
    ];

    // Commander cannot remove
    final blocked = await MatrixDayTransferService.batchRemove(
      repo: actRepo,
      entries: entries,
      session: commander,
    );
    expect(blocked.removed, 0);

    final removed = await MatrixDayTransferService.batchRemove(
      repo: actRepo,
      entries: entries,
      session: admin,
    );
    expect(removed.removed, 2);
    expect(removed.failed, 0);

    final after = await matrixRepo.watchMonthlyMatrix('2026-12').first;
    expect(after[person.id]?[5], isNotNull);
    expect(after[person.id]?[6], isNull);
    expect(after[person.id]?[7], isNull);
  });
}
