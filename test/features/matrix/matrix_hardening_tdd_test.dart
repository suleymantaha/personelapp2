import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/data/matrix_repository.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_screen.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_add_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_copy_move_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_drop_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  const admin = UserSessionState(username: 'admin', role: UserRole.admin);
  const sampleSquad = TimTableData(
    id: 1,
    timAdi: '1-B Timi',
    olusturmaTarihi: '2026-01-01',
  );
  const samplePerson = PersonelTableData(
    id: 1,
    adSoyad: 'İSMAİL YİĞİT',
    rutbe: 'J.Uzm.Çvş.',
    birlik: '1-B',
    timId: 1,
    kayitTarihi: '2026-01-01',
    aktif: true,
    isDemo: false,
  );

  Future<({AppDatabase db, ActivityRepository repo, int teamId, PersonelTableData person})>
      createSeededDb() async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO kullanici_table (kullanici_adi, sifre, rol) "
      "VALUES ('admin', 'synthetic-test-hash', 'yönetici')",
    );
    final teamId = await db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: '1-B Timi',
            olusturmaTarihi: '2026-01-01',
          ),
        );
    final personId = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'İSMAİL YİĞİT',
            rutbe: 'J.Uzm.Çvş.',
            birlik: '1-B',
            timId: Value(teamId),
            kayitTarihi: '2026-01-01',
          ),
        );
    final person = await (db.select(db.personelTable)
          ..where((p) => p.id.equals(personId)))
        .getSingle();
    return (db: db, repo: ActivityRepository(db), teamId: teamId, person: person);
  }

  group('Task 1 [P0]: Turkish dotted-I search normalization', () {
    testWidgets(
        'searching ismail, ibrahim, yigit matches İSMAİL, decomposed I\\u0307, İBRAHİM, YİĞİT',
        (tester) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const people = [
        PersonelTableData(
          id: 1,
          adSoyad: 'I\u0307SMAI\u0307L KAYA',
          rutbe: 'J.Uzm.Çvş.',
          birlik: '1-B',
          timId: 1,
          kayitTarihi: '2026-01-01',
          aktif: true,
          isDemo: false,
        ),
        PersonelTableData(
          id: 2,
          adSoyad: 'İBRAHİM DEMİR',
          rutbe: 'J.Uzm.Çvş.',
          birlik: '1-B',
          timId: 1,
          kayitTarihi: '2026-01-01',
          aktif: true,
          isDemo: false,
        ),
        PersonelTableData(
          id: 3,
          adSoyad: 'YİĞİT ARSLAN',
          rutbe: 'J.Uzm.Çvş.',
          birlik: '1-B',
          timId: 1,
          kayitTarihi: '2026-01-01',
          aktif: true,
          isDemo: false,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider
                .overrideWith((ref) => Stream.value(people)),
            allSquadsProvider
                .overrideWith((ref) => Stream.value([sampleSquad])),
            userSessionProvider.overrideWith((ref) => admin),
            monthlyMatrixProvider.overrideWith((ref, _) => Stream.value({})),
          ],
          child: const MaterialApp(home: MonthlyMatrixScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('1-B Timi'));
      await tester.pumpAndSettle();

      final searchField = find.byKey(const ValueKey('matrix-personnel-search'));
      for (final pair in [
        ('ismail', 'I\u0307SMAI\u0307L KAYA'),
        ('ibrahim', 'İBRAHİM DEMİR'),
        ('yigit', 'YİĞİT ARSLAN'),
      ]) {
        await tester.enterText(searchField, pair.$1);
        await tester.pumpAndSettle();
        expect(find.text(pair.$2), findsOneWidget,
            reason: 'Query "${pair.$1}" should match "${pair.$2}"');
      }
    });
  });

  group('Task 2 [P1]: MonthlyMatrixScreen error & loading handling', () {
    testWidgets('shows error and retry when monthlyMatrixProvider errors',
        (tester) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var attempt = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider
                .overrideWith((ref) => Stream.value([samplePerson])),
            allSquadsProvider
                .overrideWith((ref) => Stream.value([sampleSquad])),
            userSessionProvider.overrideWith((ref) => admin),
            monthlyMatrixProvider.overrideWith((ref, _) {
              attempt++;
              if (attempt == 1) {
                return Stream<Map<int, Map<int, MatrixDayCell>>>.error(
                  StateError('matrix query failed'),
                );
              }
              return Stream.value(const <int, Map<int, MatrixDayCell>>{});
            }),
          ],
          child: const MaterialApp(home: MonthlyMatrixScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('matrix query failed'), findsOneWidget);
      expect(find.text('Tekrar dene'), findsOneWidget);

      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(attempt, 2);
      expect(find.text('1-B Timi'), findsOneWidget);
    });

    testWidgets('disables export while monthlyMatrixProvider is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = StreamController<Map<int, Map<int, MatrixDayCell>>>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider
                .overrideWith((ref) => Stream.value([samplePerson])),
            allSquadsProvider
                .overrideWith((ref) => Stream.value([sampleSquad])),
            userSessionProvider.overrideWith((ref) => admin),
            monthlyMatrixProvider.overrideWith((ref, _) => controller.stream),
          ],
          child: const MaterialApp(home: MonthlyMatrixScreen()),
        ),
      );
      await tester.pump();
      await tester.pump();

      final exportBtn = tester.widget<IconButton>(
        find.byKey(const ValueKey('matrix-export-button')),
      );
      expect(exportBtn.onPressed, isNull);
    });
  });

  group('Task 3 & 8: Medical report cell gating & empty-day semantics', () {
    testWidgets(
        'medical-report-only cell cannot be dragged or selected in batch remove; empty day semantics includes comma separator',
        (tester) async {
      final reportCell = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: -12,
          assignmentId: null,
          activityName: 'Sağlık Raporu',
          duty: DutyOrLeaveType.raporlu,
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-03',
          isContinuationDay: false,
        ),
      ]);
      final dutyCell = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: 7,
          assignmentId: 77,
          activityName: 'HEYBET',
          duty: DutyOrLeaveType.heybet,
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-04',
          isContinuationDay: false,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: MatrixInteractiveCalendar(
                  person: samplePerson,
                  selectedMonth: DateTime(2026, 10),
                  daysInMonth: 31,
                  statusByDay: {3: reportCell, 4: dutyCell},
                  session: admin,
                  onTapDay: (_, __) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LongPressDraggable<int>), findsOneWidget);
      final draggable = tester.widget<LongPressDraggable<int>>(
        find.byType(LongPressDraggable<int>),
      );
      expect(draggable.data, 4);

      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == '5. gün, boş',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Seri Ekle/Çıkar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seri Çıkar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      expect(find.text('Çıkar (0)'), findsOneWidget);

      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      expect(find.text('Çıkar (1)'), findsOneWidget);
    });
  });

  group('Task 4 [P1]: MatrixRepository malformed dates, Turkish uppercase, multi-year report',
      () {
    test('handles malformed short date, Turkish lowercase duty, and multi-year report safely',
        () async {
      final seed = await createSeededDb();
      addTearDown(seed.db.close);
      final db = seed.db;
      final repo = MatrixRepository(db);

      final badActId = await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'Bozuk Tarih',
              tarih: '2026-03',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-03-01',
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: badActId,
              personelId: seed.person.id,
              gorevVeyaIzin: 'HEYBET',
              durum: AssignmentStatus.onaylandi,
              gorevTimId: Value(seed.teamId),
            ),
          );

      final metiActId = await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'Meti Kartı',
              tarih: '2026-03-10',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-03-10',
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: metiActId,
              personelId: seed.person.id,
              gorevVeyaIzin: 'meti',
              durum: AssignmentStatus.onaylandi,
              gorevTimId: Value(seed.teamId),
            ),
          );

      await db.into(db.raporKayitTable).insert(
            RaporKayitTableCompanion.insert(
              personelId: seed.person.id,
              raporBaslangic: '2020-01-01',
              raporBitis: '2030-12-31',
            ),
          );

      final matrix = await repo.watchMonthlyMatrix('2026-03').first;
      expect(matrix[seed.person.id]?[1]?.displayCode, 'RAP');
      expect(matrix[seed.person.id]?[31]?.displayCode, 'RAP');
      expect(matrix[seed.person.id]?.length, 31);

      final teamCal = await repo.getTeamMonthlyCalendar(
        timId: seed.teamId,
        timAdi: '1-B Timi',
        year: 2026,
        month: 3,
      );
      expect(teamCal.ozet.gorevTuruDagilimi.containsKey('METİ'), isTrue);
      expect(teamCal.ozet.gorevTuruDagilimi.containsKey('METI'), isFalse);
    });
  });

  group('Task 5 & 6 [P1]: Empty card cleanup & DropSheet move-with-new-card', () {
    testWidgets(
        'MatrixDayCopyMoveSheet locks actual sourceDate, shows weekdays, and deletes emptied source card on move',
        (tester) async {
      final seed = await createSeededDb();
      addTearDown(seed.db.close);

      final actId = await seed.repo.createActivityWithAssignments(
        faaliyetAdi: 'HAZIR KITA',
        tarih: '2026-10-10',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: seed.person.id,
            duty: DutyOrLeaveType.hazirKita,
            teamId: seed.teamId,
          ),
        ],
        actor: admin,
      );
      final assignment = await (seed.db.select(seed.db.faaliyetPersonelAtamaTable)
            ..where((a) => a.faaliyetId.equals(actId)))
          .getSingle();

      final entry = MatrixDayEntry(
        activityId: actId,
        assignmentId: assignment.id,
        activityName: 'HAZIR KITA',
        duty: DutyOrLeaveType.hazirKita,
        assignmentStatus: AssignmentStatus.onaylandi,
        sourceDate: '2026-10-10',
        isContinuationDay: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(seed.db),
            activityRepositoryProvider.overrideWithValue(seed.repo),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: MatrixDayCopyMoveSheet(
                person: seed.person,
                sourceDate: DateTime(2026, 10, 11),
                entry: entry,
                statusByDay: const {},
                session: admin,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pzt'), findsOneWidget);
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      expect(find.text('Seçili 0 Güne Kopyala'), findsOneWidget);

      await tester.tap(find.text('Taşı (Tek Gün)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seçili Güne Taşı'));
      await tester.pumpAndSettle();

      expect(find.text('Boş Kartı Temizle'), findsOneWidget);
      await tester.tap(find.text('Kartı Sil'));
      await tester.pumpAndSettle();

      final oldActivities = await seed.repo.getActivitiesByDate('2026-10-10');
      expect(oldActivities, isEmpty);
      final newActivities = await seed.repo.getActivitiesByDate('2026-10-15');
      expect(newActivities, hasLength(1));
    });

    testWidgets(
        'MatrixDayDropSheet in move mode with "Yeni kart oluştur" genuinely moves source assignment',
        (tester) async {
      final seed = await createSeededDb();
      addTearDown(seed.db.close);

      final srcActId = await seed.repo.createActivityWithAssignments(
        faaliyetAdi: 'HEYBET',
        tarih: '2026-10-10',
        olusturanKullanici: 'admin',
        personnelAssignments: [
          PersonnelAssignmentInput(
            personnelId: seed.person.id,
            duty: DutyOrLeaveType.heybet,
            teamId: seed.teamId,
          ),
        ],
        actor: admin,
      );
      final srcAssign = await (seed.db.select(seed.db.faaliyetPersonelAtamaTable)
            ..where((a) => a.faaliyetId.equals(srcActId)))
          .getSingle();

      final sourceCell = MatrixDayCell.fromEntries([
        MatrixDayEntry(
          activityId: srcActId,
          assignmentId: srcAssign.id,
          activityName: 'HEYBET',
          duty: DutyOrLeaveType.heybet,
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-10',
          isContinuationDay: false,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(seed.db),
            activityRepositoryProvider.overrideWithValue(seed.repo),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: MatrixDayDropSheet(
                person: seed.person,
                sourceDate: DateTime(2026, 10, 10),
                targetDate: DateTime(2026, 10, 15),
                sourceCell: sourceCell,
                session: admin,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Taşı'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni Görev Kartı Oluştur'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'YENİ HEYBET');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      // MatrixDayAddDialog keeps its saving spinner behind the cleanup dialog;
      // pump frames until the empty-card prompt appears.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.text('Boş Kartı Temizle').evaluate().isNotEmpty) break;
      }

      expect(find.text('Boş Kartı Temizle'), findsOneWidget);
      await tester.tap(find.text('Kartı Sil'));
      await tester.pumpAndSettle();

      // Source assignment must have been moved (0 left on Oct 10, 1 on Oct 15)
      final remainingSource = await (seed.db.select(
        seed.db.faaliyetPersonelAtamaTable,
      )..where((a) => a.faaliyetId.equals(srcActId)))
          .get();
      expect(remainingSource, isEmpty);

      final targetActs = await seed.repo.getActivitiesByDate('2026-10-15');
      expect(targetActs.map((a) => a.faaliyetAdi), ['YENİ HEYBET']);
    });
  });

  group('Task 8 [P2]: MatrixDayCell empty duty & MatrixDayAddDialog load error',
      () {
    test('MatrixDayCell.codeForDuty returns "-" for empty or whitespace duty',
        () {
      expect(MatrixDayCell.codeForDuty('', isPending: false), '-');
      expect(MatrixDayCell.codeForDuty('   ', isPending: false), '-');
    });

    testWidgets('MatrixDayAddDialog surfaces error notice when loading day cards fails',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await db.customSelect('SELECT 1').get();
      await db.close(); // closed open DB forces getActivitiesByDate to throw
      final repo = ActivityRepository(db);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [activityRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            home: Scaffold(
              body: MatrixDayAddDialog(
                person: samplePerson,
                date: DateTime(2026, 10, 15),
                session: admin,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('matrix-add-load-error')), findsOneWidget);
    });
  });
}
