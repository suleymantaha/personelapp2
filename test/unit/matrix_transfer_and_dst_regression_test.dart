import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:personelapp2/features/matrix/data/matrix_repository.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';

void main() {
  const admin = UserSessionState(username: 'admin', role: UserRole.admin);

  late AppDatabase db;
  late ActivityRepository actRepo;
  late MatrixRepository matrixRepo;
  late PersonnelRepository personnelRepo;
  late PersonelTableData person;
  late int squad1;
  late int squad2;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.into(db.kullaniciTable).insert(
          KullaniciTableCompanion.insert(
            kullaniciAdi: 'admin',
            sifre: const Value('hash'),
            rol: 'yönetici',
          ),
        );
    actRepo = ActivityRepository(db);
    matrixRepo = MatrixRepository(db);
    personnelRepo = PersonnelRepository(db);
    squad1 = await personnelRepo.addSquad(
      timAdi: '1-B Timi',
      olusturmaTarihi: '2026-01-01',
    );
    squad2 = await personnelRepo.addSquad(
      timAdi: '2-B Timi',
      olusturmaTarihi: '2026-01-01',
    );
    final pId = await personnelRepo.addPersonnel(
      adSoyad: 'Mehmet Demir',
      rutbe: 'J.Uzm.Çvş.',
      birlik: '1-B',
      timId: squad1,
      kayitTarihi: '2026-01-01',
    );
    person = await (db.select(db.personelTable)..where((t) => t.id.equals(pId)))
        .getSingle();
  });

  tearDown(() async => db.close());

  test(
    'move onto date covered by RaporKayitTable reports conflict, preserves source, and creates no ghost card',
    () async {
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 10),
        duty: 'HEYBET',
        newActivityName: 'HEYBET',
        session: admin,
      );
      await actRepo.addMedicalReport(
        personelId: person.id,
        raporBaslangic: '2026-12-15',
        raporBitis: '2026-12-16',
      );

      final before = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      final srcEntry = before[person.id]![10]!.entries.single;

      final res = await MatrixDayTransferService.transferEntry(
        repo: actRepo,
        person: person,
        sourceEntry: srcEntry,
        targetDate: DateTime(2026, 12, 15),
        move: true,
        session: admin,
      );

      expect(res.outcome, MatrixAssignOutcome.conflict);
      expect(await actRepo.getActivitiesByDate('2026-12-15'), isEmpty);
      final after = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      expect(after[person.id]?[10]?.displayCode, 'X');
    },
  );

  test(
    'move onto continuation day of 24-hour duty reports conflict, preserves source, and creates no ghost card',
    () async {
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 3),
        duty: 'KAZANCI',
        newActivityName: 'KAZANCI',
        session: admin,
      );
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 10),
        duty: 'HEYBET',
        newActivityName: 'HEYBET',
        session: admin,
      );

      final before = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      final srcEntry = before[person.id]![10]!.entries.single;

      // Day 4 has NO GunlukFaaliyetTable card of its own, but is covered by Day 3 KAZANCI
      final res = await MatrixDayTransferService.transferEntry(
        repo: actRepo,
        person: person,
        sourceEntry: srcEntry,
        targetDate: DateTime(2026, 12, 4),
        move: true,
        session: admin,
      );

      expect(res.outcome, MatrixAssignOutcome.conflict);
      expect(await actRepo.getActivitiesByDate('2026-12-04'), isEmpty);
      final after = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      expect(after[person.id]?[10]?.displayCode, 'X');
    },
  );

  test(
    'move of 2-day duty onto day whose second day conflicts preserves source and creates no ghost card',
    () async {
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 8),
        duty: 'HAZIR KITA',
        newActivityName: 'HAZIR KITA',
        session: admin,
      );
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 16),
        duty: 'HEYBET',
        newActivityName: 'HEYBET',
        session: admin,
      );

      final before = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      final srcEntry = before[person.id]![8]!.entries.single;

      // Moving 2-day HAZIR KITA to Dec 15 collides on Dec 16
      final res = await MatrixDayTransferService.transferEntry(
        repo: actRepo,
        person: person,
        sourceEntry: srcEntry,
        targetDate: DateTime(2026, 12, 15),
        move: true,
        session: admin,
      );

      expect(res.outcome, MatrixAssignOutcome.conflict);
      expect(await actRepo.getActivitiesByDate('2026-12-15'), isEmpty);
      final after = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      expect(after[person.id]?[8]?.displayCode, 'X');
    },
  );

  test(
    'moving a 2-day duty forward by 1 day succeeds atomically without self-conflict',
    () async {
      await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 10),
        duty: 'HAZIR KITA',
        newActivityName: 'HAZIR KITA',
        session: admin,
      );

      final before = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      final srcEntry = before[person.id]![10]!.entries.single;

      final res = await MatrixDayTransferService.transferEntry(
        repo: actRepo,
        person: person,
        sourceEntry: srcEntry,
        targetDate: DateTime(2026, 12, 11),
        move: true,
        session: admin,
      );

      expect(res.outcome, MatrixAssignOutcome.added);
      final after = await matrixRepo.watchMonthlyMatrix('2026-12').first;
      expect(after[person.id]?[10], isNull);
      expect(after[person.id]?[11]?.displayCode, 'X');
      expect(after[person.id]?[12]?.displayCode, 'X');
    },
  );

  test(
    'batchAssign with explicit fallbackActivityName does not hijack an unrelated single card on that date',
    () async {
      final otherPersonId = await personnelRepo.addPersonnel(
        adSoyad: 'Diğer Tim Personeli',
        rutbe: 'J.Er',
        birlik: '2-B',
        timId: squad2,
        kayitTarihi: '2026-01-01',
      );
      await actRepo.createActivityWithAssignments(
        faaliyetAdi: '2-B METİ FAALİYETİ',
        tarih: '2026-12-14',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: otherPersonId,
            duty: 'METİ',
            teamId: squad2,
          ),
        ],
        actor: admin,
      );

      final res = await MatrixDayTransferService.batchAssign(
        repo: actRepo,
        person: person,
        targetDates: [DateTime(2026, 12, 14)],
        duty: 'İZİNLİ',
        fallbackActivityName: 'İZİN / RAPOR',
        session: admin,
      );

      expect(res.succeeded, 1);
      final cards = await actRepo.getActivitiesByDate('2026-12-14');
      expect(
        cards.map((c) => c.faaliyetAdi),
        containsAll(['2-B METİ FAALİYETİ', 'İZİN / RAPOR']),
      );
    },
  );

  test(
    'assignToDate resolves taskTeamId from database history/membership rather than stale in-memory person.timId',
    () async {
      await personnelRepo.updatePersonnel(
        person.copyWith(timId: Value(squad2)),
        tarih: '2026-12-10',
      );

      // Caller still holds stale `person` snapshot with timId == squad1
      final res = await MatrixDayTransferService.assignToDate(
        repo: actRepo,
        person: person,
        targetDate: DateTime(2026, 12, 20),
        duty: 'HEYBET',
        newActivityName: 'HEYBET',
        session: admin,
      );
      expect(res.isSuccess, isTrue);

      final assignments = await db.select(db.faaliyetPersonelAtamaTable).get();
      expect(assignments.single.gorevTimId, squad2);
    },
  );

  test(
    'DutyCoverage.coveredDates uses calendar day arithmetic instead of 24-hour Duration',
    () {
      // A timestamp at 23:30 (or across a 25-hour DST day where +24h stays on same calendar day
      // if at 00:00, or where +1 calendar day must advance the date cleanly):
      expect(
        DutyCoverage.coveredDates(
          startDate: '2026-10-25',
          duty: 'HAZIR KITA',
        ),
        ['2026-10-25', '2026-10-26'],
      );
      expect(
        DutyCoverage.coveredDates(
          startDate: '2026-02-28',
          duty: 'KAZANCI',
        ),
        ['2026-02-28', '2026-03-01'],
      );
    },
  );
}
