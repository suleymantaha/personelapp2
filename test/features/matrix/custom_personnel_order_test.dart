import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
import 'package:personelapp2/features/matrix/data/matrix_repository.dart';
import 'package:personelapp2/features/matrix/services/excel_xml_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/matrix/domain/matrix_personnel_order.dart';
import 'package:personelapp2/features/activity/domain/activity_assignment_order.dart';

void main() {
  PersonelTableData person(
          int id, String name, String rank, int team, int? order) =>
      PersonelTableData(
          id: id,
          adSoyad: name,
          rutbe: rank,
          birlik: '',
          timId: team,
          aktif: true,
          isDemo: false,
          kayitTarihi: '',
          sortOrder: order);
  TimTableData team(int id, String name, int? order) =>
      TimTableData(id: id, timAdi: name, olusturmaTarihi: '', sortOrder: order);
  FaaliyetPersonelAtamaTableData assignment(PersonelTableData p) =>
      FaaliyetPersonelAtamaTableData(
          id: p.id,
          faaliyetId: 1,
          personelId: p.id,
          gorevTimId: p.timId,
          gorevTimAdi: '1-B Timi',
          gorevVeyaIzin: 'HEYBET',
          durum: 'onaylandi');

  test('matrix uses saved team and person order before rank and name', () {
    final people = [
      person(1, 'Ali', 'J.Alb.', 1, 1),
      person(2, 'Zeki', 'J.Er', 1, 0),
      person(3, 'Veli', 'J.Er', 2, 0),
      person(4, 'Yeni', 'J.Alb.', 1, null),
    ];
    final result = orderMatrixPersonnel(
        people, [team(1, '1-B Timi', 1), team(2, '2-B Timi', 0)]);
    expect(result.map((p) => p.id), [3, 2, 1, 4]);
    expect(people.map((p) => p.id), [1, 2, 3, 4]);
  });

  test('exports preserve rank but use saved order instead of name for ties',
      () {
    final people = [
      person(1, 'Ali', 'J.Er', 1, 1),
      person(2, 'Zeki', 'J.Er', 1, 0),
      person(3, 'Veli', 'J.Alb.', 1, 2),
    ];
    final result = orderAssignmentsForExport(people.map(assignment),
        {for (final p in people) p.id: p}, {1: '1-B Timi'});
    expect(result.map((a) => a.personelId), [3, 2, 1]);
  });

  test('old records without custom order keep official rank/name fallback', () {
    final people = [
      person(1, 'Zeki', 'J.Er', 1, null),
      person(2, 'Ali', 'J.Er', 1, null)
    ];
    expect(
        orderMatrixPersonnel(people, [team(1, '1-B Timi', null)])
            .map((p) => p.id),
        [2, 1]);
  });
  test('native matrix Excel stores names in the saved row order', () {
    final people = [
      person(1, 'Ali', 'J.Alb.', 1, 1),
      person(2, 'Zeki', 'J.Er', 1, 0)
    ];
    final rows = orderMatrixPersonnel(people, [team(1, '1-B Timi', 0)]);
    final bytes = ExcelXmlGenerator.generateExcelBytes(
        personnel: rows, matrixData: {}, year: 2026, month: 10);
    final sheet = Excel.decodeBytes(bytes).tables.values.single;
    expect(sheet.rows.skip(1).map((r) => r[2]?.value.toString()).take(2),
        ['Zeki', 'Ali']);
  });

  test('equal ranks in a combined unit follow saved historical team order', () {
    final a = person(1, 'Ali', 'J.Er', 1, 0);
    final b = person(2, 'Zeki', 'J.Er', 2, 0);
    final rows = [assignment(a), assignment(b)];
    final ordered = orderAssignmentsForExport(
        rows, {1: a, 2: b}, {1: '1-B Timi', 2: '2-B Timi'},
        squadOrders: {1: 1, 2: 0});
    expect(ordered.map((a) => a.personelId), [2, 1]);
  });

  test('missing teams sort after known teams with a consistent order', () {
    final people = [
      person(1, 'A', 'J.Er', 1, null),
      person(2, 'B', 'J.Er', 2, null),
      person(3, 'C', 'J.Er', 3, null)
    ];
    final squads = [team(1, '1-B Timi', 1), team(3, '3-B Timi', 0)];
    for (final input in [
      people,
      people.reversed.toList(),
      [people[1], people[2], people[0]]
    ]) {
      expect(orderMatrixPersonnel(input, squads).map((p) => p.id), [3, 1, 2]);
    }
  });

  test(
      'team monthly calendar day card orders personnel like monthly matrix instead of alphabetically',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.kullaniciTable).insert(
          KullaniciTableCompanion.insert(
            kullaniciAdi: 'admin',
            sifre: const Value('hash'),
            rol: 'yönetici',
          ),
        );
    final squadId = await db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: '2-B Timi',
            olusturmaTarihi: '2026-01-01',
          ),
        );
    final aliId = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Ali Yılmaz',
            rutbe: 'J.Er',
            birlik: '2-B',
            timId: Value(squadId),
            kayitTarihi: '2026-01-01',
            sortOrder: const Value(2),
          ),
        );
    final zekiId = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Zeki Kaya',
            rutbe: 'J.Uzm.Çvş.',
            birlik: '2-B',
            timId: Value(squadId),
            kayitTarihi: '2026-01-01',
            sortOrder: const Value(0),
          ),
        );
    final mehmetId = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Mehmet Demir',
            rutbe: 'J.Onb.',
            birlik: '2-B',
            timId: Value(squadId),
            kayitTarihi: '2026-01-01',
            sortOrder: const Value(1),
          ),
        );

    await ActivityRepository(db).createActivityWithAssignments(
      faaliyetAdi: 'HAZIR KITA',
      tarih: '2026-12-18',
      olusturanKullanici: 'admin',
      personnelAssignments: [
        PersonnelAssignmentInput(
          personnelId: aliId,
          duty: 'HAZIR KITA',
          teamId: squadId,
        ),
        PersonnelAssignmentInput(
          personnelId: zekiId,
          duty: 'HAZIR KITA',
          teamId: squadId,
        ),
        PersonnelAssignmentInput(
          personnelId: mehmetId,
          duty: 'HAZIR KITA',
          teamId: squadId,
        ),
      ],
      actor: const UserSessionState(username: 'admin', role: UserRole.admin),
    );

    final cal = await MatrixRepository(db).getTeamMonthlyCalendar(
      timId: squadId,
      timAdi: '2-B Timi',
      year: 2026,
      month: 12,
    );
    final day18 = cal.gunler.firstWhere((d) => d.gunIndex == 18);
    expect(
      day18.gorevGruplari.single.personelAdlari,
      ['Zeki Kaya', 'Mehmet Demir', 'Ali Yılmaz'],
    );
    expect(
      day18.gorevliPersonelAdlari,
      ['Zeki Kaya', 'Mehmet Demir', 'Ali Yılmaz'],
    );
  });

  testWidgets(
      'PersonnelXView orders teams and card members identically to MonthlyMatrixScreen',
      (tester) async {
    final squads = [team(1, '1-B Timi', 1), team(2, '2-B Timi', 0)];
    final people = [
      person(11, 'Ali Yılmaz', 'J.Er', 1, 1),
      person(12, 'Zeki Kaya', 'J.Uzm.Çvş.', 1, 0),
      person(21, 'Burak Demir', 'J.Er', 2, 0),
    ];
    final data = TeamAnalytics(
      filter: AnalyticsFilter(start: '2026-10-01', end: '2026-10-31'),
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      entries: [
        // Ali has MORE X days (3 X) and comes first alphabetically,
        // but Zeki (sortOrder: 0, J.Uzm.Çvş.) must appear first inside 1-B card!
        AnalyticsEntry(
          activityId: 1,
          activityName: 'METİ',
          sourceDate: '2026-10-01',
          personnelId: 11,
          personnelName: 'Ali Yılmaz',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'METİ',
          status: 'onaylandi',
          coveredDates: const ['2026-10-01', '2026-10-02', '2026-10-03'],
        ),
        AnalyticsEntry(
          activityId: 2,
          activityName: 'METİ',
          sourceDate: '2026-10-01',
          personnelId: 12,
          personnelName: 'Zeki Kaya',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'METİ',
          status: 'onaylandi',
          coveredDates: const ['2026-10-01'],
        ),
        AnalyticsEntry(
          activityId: 3,
          activityName: 'HEYBET',
          sourceDate: '2026-10-01',
          personnelId: 21,
          personnelName: 'Burak Demir',
          teamId: 2,
          teamName: '2-B Timi',
          duty: 'HEYBET',
          status: 'onaylandi',
          coveredDates: const ['2026-10-01'],
        ),
      ],
    );
    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            PersonnelXView(
              summary: summary,
              personnel: people,
              squads: squads,
              showMatrixButton: false,
            ),
          ],
        ),
      ),
    ));

    // Team 2 (sortOrder: 0) must appear above Team 1 (sortOrder: 1).
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-group-2'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-group-1'))).dy),
    );

    await tester.tap(find.byKey(const ValueKey('x-group-1')));
    await tester.pumpAndSettle();

    // Inside Team 1, Zeki (id: 12, sortOrder: 0) must appear above Ali (id: 11, sortOrder: 1).
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('x-person-12'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('x-person-11'))).dy),
    );
  });
}
