import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/analytics/data/team_analytics_repository.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';

void main() {
  final october = AnalyticsFilter(start: '2026-10-01', end: '2026-10-31');
  const admin = UserSessionState(username: 'admin', role: UserRole.admin);

  AnalyticsEntry makeEntry({
    required int activityId,
    required int personId,
    required String personName,
    required int? teamId,
    required String teamName,
    required String duty,
    required String sourceDate,
    List<String>? coveredDates,
  }) =>
      AnalyticsEntry(
        activityId: activityId,
        activityName: 'Faaliyet #$activityId',
        sourceDate: sourceDate,
        personnelId: personId,
        personnelName: personName,
        teamId: teamId,
        teamName: teamName,
        duty: duty,
        status: 'onaylandi',
        coveredDates: coveredDates ?? [sourceDate],
      );

  test(
      'includes 0-X active roster personnel in team min/avg, balance score, and executive summary',
      () {
    // 5-person squad where 2 members take 10 X each and 3 members take 0 X.
    final roster = [
      for (var i = 1; i <= 5; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: 'Personel $i',
          rank: 'Er',
          teamId: 1,
          teamName: '1-B Timi',
        ),
    ];
    final entries = [
      for (var day = 1; day <= 10; day++) ...[
        makeEntry(
          activityId: day,
          personId: 1,
          personName: 'Personel 1',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'GÜLÜŞKÜR',
          sourceDate: '2026-10-${day.toString().padLeft(2, '0')}',
        ),
        makeEntry(
          activityId: day,
          personId: 2,
          personName: 'Personel 2',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'GÜLÜŞKÜR',
          sourceDate: '2026-10-${day.toString().padLeft(2, '0')}',
        ),
      ],
    ];

    final data = TeamAnalytics(
      filter: october,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      rosterPersonnel: roster,
      currentHeadcount: 5,
      entries: entries,
    );

    final ledger = PeriodDutyLedger.fromAnalytics(data);
    final team1 = ledger.teamById(1)!;
    final team2 = ledger.teamById(2)!;

    expect(team1.rosterCount, 5);
    expect(team1.activePersonnelCount, 2);
    expect(team1.zeroDutyCount, 3);
    expect(team1.totalXDays, 20);
    expect(team1.minX, 0);
    expect(team1.maxX, 10);
    expect(team1.averageXPerPerson, closeTo(4.0, 0.001));

    // Authorized team with 0 records stays visible with 0 X.
    expect(team2.totalXDays, 0);
    expect(team2.rosterCount, 0);

    // Balance score reflects dispersion (two 10s vs three 0s is unbalanced, not 100!).
    expect(ledger.balanceScore, lessThan(50));
    expect(ledger.zeroDutyCount, 3);
    expect(ledger.personnel.where((p) => p.xDays == 0), hasLength(3));

    // ExecutiveSummary stays 100% aligned with PeriodDutyLedger.
    final summary = AnalyticsExecutiveSummary.fromAnalytics(data);
    expect(summary.totalXDays, ledger.totalXDays);
    expect(summary.balanceScore, ledger.balanceScore);
    expect(summary.personnel.length, 5);
    expect(summary.teamById(1)!.minX, 0);
    expect(summary.teamById(1)!.averageXPerPerson, closeTo(4.0, 0.001));
  });

  test(
      'classifies team duties vs individual duties and filters cleanly by DutyScaleFilter',
      () {
    // 1-B has 6 roster members; 2-B has 4 roster members.
    final roster = [
      for (var i = 1; i <= 6; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: '1B-$i',
          rank: 'Er',
          teamId: 1,
          teamName: '1-B Timi',
        ),
      for (var i = 101; i <= 104; i++)
        AnalyticsRosterPerson(
          personnelId: i,
          personnelName: '2B-$i',
          rank: 'Er',
          teamId: 2,
          teamName: '2-B Timi',
        ),
    ];

    final data = TeamAnalytics(
      filter: october,
      teams: const {1: '1-B Timi', 2: '2-B Timi'},
      rosterPersonnel: roster,
      entries: [
        // Activity 10: 4 people from 1-B => Team Duty (4 >= 3).
        for (var i = 1; i <= 4; i++)
          makeEntry(
            activityId: 10,
            personId: i,
            personName: '1B-$i',
            teamId: 1,
            teamName: '1-B Timi',
            duty: 'GÜLÜŞKÜR',
            sourceDate: '2026-10-03',
            coveredDates: const ['2026-10-03', '2026-10-04'],
          ),
        // Activity 11: 1 person from 1-B => Individual Duty (1 person never counts as team duty).
        makeEntry(
          activityId: 11,
          personId: 5,
          personName: '1B-5',
          teamId: 1,
          teamName: '1-B Timi',
          duty: 'NÖBETÇİ',
          sourceDate: '2026-10-05',
        ),
        // Activity 12: 2 people from 6-person 1-B (33% < 40% and < 3) => Individual Duty.
        for (var i = 5; i <= 6; i++)
          makeEntry(
            activityId: 12,
            personId: i,
            personName: '1B-$i',
            teamId: 1,
            teamName: '1-B Timi',
            duty: 'DEVRİYE',
            sourceDate: '2026-10-06',
          ),
        // Activity 13: 2 people from 4-person 2-B (50% >= 40% and >= 2) => Team Duty.
        for (var i = 101; i <= 102; i++)
          makeEntry(
            activityId: 13,
            personId: i,
            personName: '2B-$i',
            teamId: 2,
            teamName: '2-B Timi',
            duty: 'HAZIR KITA',
            sourceDate: '2026-10-07',
          ),
      ],
    );

    final all = PeriodDutyLedger.fromAnalytics(data);
    final t1 = all.teamById(1)!;
    expect(t1.totalXDays, 11); // (4 * 2) + 1 + 2
    expect(t1.teamDutyXDays, 8);
    expect(t1.individualDutyXDays, 3);
    expect(t1.teamOccurrenceCount, 1);
    expect(t1.individualOccurrenceCount, 2);

    final t2 = all.teamById(2)!;
    expect(t2.teamDutyXDays, 2);
    expect(t2.teamOccurrenceCount, 1);
    expect(t2.individualOccurrenceCount, 0);

    final teamOnly = PeriodDutyLedger.fromAnalytics(
      data,
      scaleFilter: DutyScaleFilter.teamOnly,
    );
    expect(teamOnly.teamById(1)!.totalXDays, 8);
    expect(teamOnly.teamById(1)!.rosterCount, 6);
    expect(teamOnly.duties.map((d) => d.duty), ['GÜLÜŞKÜR', 'HAZIR KITA']);

    final individualOnly = PeriodDutyLedger.fromAnalytics(
      data,
      scaleFilter: DutyScaleFilter.individualOnly,
    );
    expect(individualOnly.teamById(1)!.totalXDays, 3);
    expect(individualOnly.teamById(2)!.totalXDays, 0);
    expect(individualOnly.duties.map((d) => d.duty), ['DEVRİYE', 'NÖBETÇİ']);
  });

  test(
      'repository loads active period roster with historical team membership and excludes demo/inactive',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TeamAnalyticsRepository(db);

    final t1 = await db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: '1-B Timi',
            olusturmaTarihi: '2026-01-01',
          ),
        );
    final t2 = await db.into(db.timTable).insert(
          TimTableCompanion.insert(
            timAdi: '2-B Timi',
            olusturmaTarihi: '2026-01-01',
          ),
        );

    final pActiveDuty = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Görevli Er',
            rutbe: 'Er',
            birlik: 'Test',
            timId: Value(t1),
            kayitTarihi: '2026-01-01',
          ),
        );
    final pZeroDuty = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Sıfır Görevli Er',
            rutbe: 'Onb.',
            birlik: 'Test',
            timId: Value(t1),
            kayitTarihi: '2026-01-01',
          ),
        );
    // Transferred from t1 (Oct) to t2 (Nov): in October should resolve to t1!
    final pTransferredInNov = await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Kasım Nakil Er',
            rutbe: 'Uzm.Çvş.',
            birlik: 'Test',
            timId: Value(t2),
            kayitTarihi: '2026-01-01',
          ),
        );
    await db.into(db.timUyelikGecmisiTable).insert(
          TimUyelikGecmisiTableCompanion.insert(
            personelId: pTransferredInNov,
            timId: Value(t1),
            tarih: '2026-01-01',
            islem: 'eklendi',
          ),
        );
    await db.into(db.timUyelikGecmisiTable).insert(
          TimUyelikGecmisiTableCompanion.insert(
            personelId: pTransferredInNov,
            timId: Value(t2),
            tarih: '2026-11-05',
            islem: 'eklendi',
          ),
        );

    // Inactive & demo should not inflate active roster.
    await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Pasif Er',
            rutbe: 'Er',
            birlik: 'Test',
            aktif: const Value(false),
            timId: Value(t1),
            kayitTarihi: '2026-01-01',
          ),
        );
    await db.into(db.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Demo Er',
            rutbe: 'Er',
            birlik: 'Test',
            isDemo: const Value(true),
            timId: Value(t1),
            kayitTarihi: '2026-01-01',
          ),
        );

    final actId = await db.into(db.gunlukFaaliyetTable).insert(
          GunlukFaaliyetTableCompanion.insert(
            faaliyetAdi: 'Gülüşkür',
            tarih: '2026-10-10',
            olusturanKullanici: 'admin',
            olusturmaTarihi: '2026-10-10',
          ),
        );
    await db.into(db.faaliyetPersonelAtamaTable).insert(
          FaaliyetPersonelAtamaTableCompanion.insert(
            faaliyetId: actId,
            personelId: pActiveDuty,
            gorevVeyaIzin: 'GÜLÜŞKÜR',
            durum: 'onaylandi',
            gorevTimId: Value(t1),
            gorevTimAdi: const Value('1-B Timi'),
          ),
        );

    final data = await repo.load(october, admin);
    final ledger = PeriodDutyLedger.fromAnalytics(data);

    // All 3 active 1-B members in October (including 0-X ones and Nov transferee) are in t1!
    expect(
      data.rosterPersonnel.map((p) => p.personnelId).toSet(),
      {pActiveDuty, pZeroDuty, pTransferredInNov},
    );
    final team1 = ledger.teamById(t1)!;
    expect(team1.rosterCount, 3);
    expect(team1.zeroDutyCount, 2);
    expect(team1.minX, 0);
    // GÜLÜŞKÜR covers 2 days (Oct 10 & Oct 11) => 2 X across 3 roster members.
    expect(team1.totalXDays, 2);
    expect(team1.averageXPerPerson, closeTo(2 / 3, 0.001));
  });
}
