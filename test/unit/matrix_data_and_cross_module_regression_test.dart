import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/badge_palette.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/presentation/roster_output_preview_screen.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/analytics/data/team_analytics_repository.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/matrix/data/matrix_repository.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/watch_roster/domain/watch_roster.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const admin = UserSessionState(username: 'admin', role: UserRole.admin);

  late AppDatabase db;
  late ActivityRepository actRepo;
  late MatrixRepository matrixRepo;
  late PersonnelRepository personnelRepo;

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
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'commander with null kullaniciTable.timId still sees owned squad matrix',
    () async {
      final commanderId = await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
              kullaniciAdi: 'komutan1',
              sifre: const Value('hash'),
              rol: 'tim_komutani',
              timId: const Value(null),
            ),
          );
      final squadId = await db.into(db.timTable).insert(
            TimTableCompanion.insert(
              timAdi: '1-B Timi',
              timKomutaniId: Value(commanderId),
              olusturmaTarihi: '2026-01-01',
            ),
          );
      final personId = await personnelRepo.addPersonnel(
        adSoyad: 'Ahmet Yılmaz',
        rutbe: 'J.Uzm.Çvş.',
        birlik: '1-B',
        timId: squadId,
        kayitTarihi: '2026-01-01',
      );
      await actRepo.createActivityWithAssignments(
        faaliyetAdi: 'HEYBET',
        tarih: '2026-10-05',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: personId,
            duty: 'HEYBET',
            teamId: squadId,
          ),
        ],
        actor: admin,
      );

      final matrix = await matrixRepo
          .watchMonthlyMatrix('2026-10', commanderUsername: 'komutan1')
          .first;
      expect(matrix[personId]?[5]?.displayCode, 'X');
    },
  );

  testWidgets(
    '20-X rule excludes personnel exceeding 20 X across squad transfer and null commander timId',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final commanderId = await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
              kullaniciAdi: 'komutan2',
              sifre: const Value('hash'),
              rol: 'tim_komutani',
              timId: const Value(null),
            ),
          );
      final squadA = await personnelRepo.addSquad(
        timAdi: '1-B Timi',
        olusturmaTarihi: '2026-01-01',
      );
      final squadB = await db.into(db.timTable).insert(
            TimTableCompanion.insert(
              timAdi: '2-B Timi',
              timKomutaniId: Value(commanderId),
              olusturmaTarihi: '2026-01-01',
            ),
          );
      final personId = await personnelRepo.addPersonnel(
        adSoyad: 'Transfer Personel',
        rutbe: 'J.Uzm.Çvş.',
        birlik: '2-B',
        timId: squadB,
        kayitTarihi: '2026-01-01',
      );

      // 15 days in Squad A (1..15) + 6 days in Squad B (16..21) = 21 X days
      for (var day = 1; day <= 21; day++) {
        final date = '2026-10-${day.toString().padLeft(2, '0')}';
        await actRepo.createActivityWithAssignments(
          faaliyetAdi: 'HEYBET',
          tarih: date,
          olusturanKullanici: 'admin',
          personnelAssignments: [
            PersonnelAssignmentInput(
              personnelId: personId,
              duty: 'HEYBET',
              teamId: day <= 15 ? squadA : squadB,
            ),
          ],
          actor: admin,
        );
      }

      final rows = [
        MilitaryRosterRow(
          sNu: 1,
          personelId: personId,
          birligi: '2-B',
          rutbe: 'J.Uzm.Çvş.',
          adSoyad: 'Transfer Personel',
          diger: '',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            userSessionProvider.overrideWith(
              (ref) => UserSessionState(
                username: 'komutan2',
                role: UserRole.teamCommander,
                timId: squadB,
              ),
            ),
          ],
          child: MaterialApp(
            home: RosterOutputPreviewScreen(
              date: '2026-10-25',
              sources: const [],
              rows: rows,
              loadRows: () async => rows,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('roster-matrix-rule-preview')));
      await tester.pumpAndSettle();

      expect(find.text('0 kişi çıktıda'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    },
  );

  test(
    'Tim disi watch duty is visible in WatchRoster and Analytics X summary without marking unknownTeamAssignments',
    () async {
      final officerId = await personnelRepo.addPersonnel(
        adSoyad: 'Karargah Subayi',
        rutbe: 'Teğmen',
        birlik: 'K.H',
        timId: null,
        kayitTarihi: '2026-01-01',
      );
      await actRepo.createActivityWithAssignments(
        faaliyetAdi: 'NÖBET',
        tarih: '2026-10-10',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: officerId,
            duty: 'NÖB. SB.',
            isOutsideTeam: true,
          ),
        ],
        actor: admin,
      );

      final analytics = await TeamAnalyticsRepository(db).load(
        AnalyticsFilter(start: '2026-10-01', end: '2026-10-31'),
        admin,
      );
      expect(analytics.unknownTeamAssignments, 0);
      expect(analytics.entries.map((e) => e.personnelId), contains(officerId));

      final watch = WatchRoster(analytics);
      expect(watch.records('2026-10-10', 'NÖB. SB.'), hasLength(1));
      expect(
        watch.records('2026-10-10', 'NÖB. SB.').single.personnel.single.personnelId,
        officerId,
      );

      final summary = AnalyticsExecutiveSummary.fromAnalytics(analytics);
      expect(summary.totalXDays, 2); // NÖB. SB. spans 2 days (10-11 Oct)
      expect(
        summary.personnel.singleWhere((p) => p.personnelId == officerId).xDays,
        2,
      );
    },
  );

  test(
    'RaporKayitTable medical reports appear as RAP in MonthlyMatrix and count in analytics leaveDays',
    () async {
      final squadId = await personnelRepo.addSquad(
        timAdi: '1-B Timi',
        olusturmaTarihi: '2026-01-01',
      );
      final personId = await personnelRepo.addPersonnel(
        adSoyad: 'Raporlu Personel',
        rutbe: 'J.Uzm.Çvş.',
        birlik: '1-B',
        timId: squadId,
        kayitTarihi: '2026-01-01',
      );
      await actRepo.addMedicalReport(
        personelId: personId,
        raporBaslangic: '2026-10-12',
        raporBitis: '2026-10-14',
        aciklama: 'Hastane istirahati',
      );

      final matrix = await matrixRepo.watchMonthlyMatrix('2026-10').first;
      expect(matrix[personId]?[12]?.displayCode, 'RAP');
      expect(matrix[personId]?[13]?.displayCode, 'RAP');
      expect(matrix[personId]?[14]?.displayCode, 'RAP');
      expect(matrix[personId]?[15], isNull);

      final analytics = await TeamAnalyticsRepository(db).load(
        AnalyticsFilter(start: '2026-10-01', end: '2026-10-31'),
        admin,
      );
      expect(analytics.leaveDaysByPersonnel[personId], 3);
    },
  );

  test(
    'deleteSquad succeeds when timUyelikGecmisiTable references the deleted squad',
    () async {
      final squadId = await personnelRepo.addSquad(
        timAdi: 'Silinecek Tim',
        olusturmaTarihi: '2026-01-01',
      );
      final personId = await personnelRepo.addPersonnel(
        adSoyad: 'Tim Üyesi',
        rutbe: 'J.Er',
        birlik: '1-B',
        timId: squadId,
        kayitTarihi: '2026-01-01',
      );

      final deleted = await personnelRepo.deleteSquad(squadId);
      expect(deleted, 1);

      final updatedPerson = await (db.select(db.personelTable)
            ..where((p) => p.id.equals(personId)))
          .getSingle();
      expect(updatedPerson.timId, isNull);
    },
  );

  test(
    'MatrixDayCell normalizes Turkish i/İ casing and prioritizes operational X over leave on conflict',
    () {
      final leaveLower = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: 1,
          activityName: 'İzin',
          duty: 'İzinli',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-05',
          isContinuationDay: false,
        ),
      ]);
      final restLower = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: 2,
          activityName: 'İstirahat',
          duty: 'İstirahatli',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-06',
          isContinuationDay: false,
        ),
      ]);
      expect(leaveLower.displayCode, 'İZ');
      expect(restLower.displayCode, 'İST');

      final conflictCell = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: 10,
          activityName: 'İzin Kartı',
          duty: 'İZİNLİ',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-07',
          isContinuationDay: false,
        ),
        const MatrixDayEntry(
          activityId: 12,
          activityName: 'HEYBET',
          duty: 'HEYBET',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-07',
          isContinuationDay: false,
        ),
      ]);
      expect(conflictCell.hasConflict, isTrue);
      expect(conflictCell.displayCode, 'X');
      expect(MatrixDayCell.codeForDuty('RAPORLU', isPending: false), 'RAP');
      expect(MatrixDayCell.codeForDuty('İZİNLİ', isPending: true), 'B');
    },
  );

  test(
    'getTeamMonthlyCalendar orders same-day ISO timestamp and date-only membership history by id DESC',
    () async {
      final squadA = await personnelRepo.addSquad(
        timAdi: '1-B',
        olusturmaTarihi: '2026-01-01',
      );
      final squadB = await personnelRepo.addSquad(
        timAdi: '2-B',
        olusturmaTarihi: '2026-01-01',
      );
      // addPersonnel writes kayitTarihi with ISO timestamp '2026-10-01T08:30:00'
      final personId = await personnelRepo.addPersonnel(
        adSoyad: 'Aynı Gün Transfer',
        rutbe: 'J.Er',
        birlik: '1-B',
        timId: squadA,
        kayitTarihi: '2026-10-01T08:30:00',
      );
      final row = await (db.select(db.personelTable)
            ..where((p) => p.id.equals(personId)))
          .getSingle();
      // updatePersonnel writes date-only '2026-10-01' with higher id
      await personnelRepo.updatePersonnel(
        row.copyWith(timId: Value(squadB)),
        tarih: '2026-10-01',
      );
      await actRepo.createActivityWithAssignments(
        faaliyetAdi: 'HEYBET',
        tarih: '2026-10-05',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: personId,
            duty: 'HEYBET',
            teamId: squadB,
          ),
        ],
        actor: admin,
      );

      final calB = await matrixRepo.getTeamMonthlyCalendar(
        timId: squadB,
        timAdi: '2-B',
        year: 2026,
        month: 10,
      );
      // Person belonged to squadB all 31 days of October (1 duty day / 31 available days)
      expect(calB.ozet.ortalamaYukYuzdesi, closeTo(100 / 31, 0.01));
    },
  );

  test('DutyAbbreviationMapper recognizes all watch and kazanci duties', () {
    expect(DutyAbbreviationMapper.getAbbreviation('NÖB. SB.'), isNot('NÖB'));
    expect(DutyAbbreviationMapper.getAbbreviation('TTZA NÖB.'), 'TTZ');
    expect(DutyAbbreviationMapper.getAbbreviation('KULE NÖB.'), 'KUL');
    expect(DutyAbbreviationMapper.getAbbreviation('KAZANCI'), 'KZN');
    expect(
      DutyAbbreviationMapper.getBadgeBgColor('TTZA NÖB.'),
      isNot(BadgePalette.neutral.lightBackground),
    );
  });
}
