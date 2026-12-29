import 'dart:ui' show Locale;
import 'package:drift/drift.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/task_team_history.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import '../domain/analytics_duty_resolver.dart';
import '../domain/monthly_analytics_rows.dart';
import '../domain/team_analytics.dart';

/// Reads existing assignment and roster snapshots. Never mutates source data.
class TeamAnalyticsRepository {
  TeamAnalyticsRepository(this.db);
  final AppDatabase db;

  Future<TeamAnalytics> load(
    AnalyticsFilter filter,
    UserSessionState? actor,
  ) async {
    if (actor == null) return TeamAnalytics(filter: filter, entries: const []);
    return db.transaction(() async {
      final scope = actor.isAdmin
          ? null
          : await PersonnelRepository(db).currentCommanderTeam(actor.username);
      if (!actor.isAdmin && scope == null) {
        return TeamAnalytics(filter: filter, entries: const []);
      }
      final allTeams = await db.select(db.timTable).get();
      final allTeamNames = {for (final t in allTeams) t.id: t.timAdi};
      final names = {
        for (final t in allTeams)
          if (scope == null || t.id == scope) t.id: t.timAdi,
      };
      final rows = await _rows(filter);
      final personnel = db.personelTable;
      final nameRows = await (db.selectOnly(personnel)
            ..addColumns([personnel.adSoyad])
            ..where(personnel.isDemo.equals(false)))
          .get();
      final dutyResolver = AnalyticsDutyResolver(
        nameRows.map((r) => r.read(personnel.adSoyad)).whereType<String>(),
      );
      final headcount = await _currentHeadcount(scope, filter.teamId);
      final roster = await _periodRoster(
        filter: filter,
        scope: scope,
        allTeamNames: allTeamNames,
      );
      final reportLeaves = await _medicalReportDates(
        filter,
        scope: scope,
        rosterIds: roster.map((r) => r.personnelId).toSet(),
        rows: rows,
      );
      return _aggregate(
        rows,
        filter,
        names,
        scope,
        actor.isAdmin,
        roster: roster,
        headcount: headcount,
        headcountAsOf: DateTime.now(),
        dutyResolver: dutyResolver,
        reportLeaves: reportLeaves,
      );
    });
  }

  Future<List<AnalyticsRosterPerson>> _periodRoster({
    required AnalyticsFilter filter,
    required int? scope,
    required Map<int, String> allTeamNames,
  }) async {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final activePeople = await (db.select(db.personelTable)
          ..where(
            (p) => p.aktif.equals(true) & p.isDemo.equals(false),
          ))
        .get();
    if (activePeople.isEmpty) return const [];

    final historyRows = await db
        .customSelect(
          'SELECT DISTINCT personel_id FROM tim_uyelik_gecmisi_table',
        )
        .get();
    final hasHistory = {
      for (final row in historyRows) row.read<int>('personel_id'),
    };
    final historyResolver = TaskTeamHistory(db);
    final roster = <AnalyticsRosterPerson>[];

    for (final person in activePeople) {
      int? teamId = person.timId;
      String? teamName = teamId == null ? null : allTeamNames[teamId];
      if (hasHistory.contains(person.id)) {
        final snapshot = await historyResolver.resolve(person.id, filter.end);
        if (snapshot != null) {
          teamId = snapshot.teamId;
          teamName = snapshot.teamId == null
              ? snapshot.teamName
              : (allTeamNames[snapshot.teamId] ?? snapshot.teamName);
        } else {
          final regDay = TaskTeamHistory.validDay(person.kayitTarihi);
          if (regDay != null && regDay.compareTo(filter.end) > 0) {
            continue;
          }
        }
      }
      if (scope != null && teamId != scope) continue;
      if (filter.teamId != null && teamId != filter.teamId) continue;
      roster.add(
        AnalyticsRosterPerson(
          personnelId: person.id,
          personnelName: person.adSoyad,
          rank: person.rutbe,
          sortOrder: person.sortOrder,
          teamId: teamId,
          teamName: teamName ??
              (teamId == null
                  ? l10n.commonOutOfSquad
                  : l10n.analyticsTeamFallbackName(teamId)),
        ),
      );
    }
    return roster;
  }

  Future<Map<int, Set<String>>> _medicalReportDates(
    AnalyticsFilter filter, {
    required int? scope,
    required Set<int> rosterIds,
    required List<TypedResult> rows,
  }) async {
    final scoped = scope != null || filter.teamId != null;
    final eligibleIds = <int>{...rosterIds};
    if (scoped) {
      for (final row in rows) {
        final a = row.readTable(db.faaliyetPersonelAtamaTable);
        if (scope != null && a.gorevTimId != scope) continue;
        if (filter.teamId != null && a.gorevTimId != filter.teamId) continue;
        eligibleIds.add(a.personelId);
      }
      if (eligibleIds.isEmpty) return const {};
    }
    final query = db.select(db.raporKayitTable).join([
      innerJoin(
        db.personelTable,
        db.personelTable.id.equalsExp(db.raporKayitTable.personelId),
      ),
    ])
      ..where(
        db.personelTable.isDemo.equals(false) &
            db.raporKayitTable.raporBaslangic.isSmallerOrEqualValue(
              filter.end,
            ) &
            db.raporKayitTable.raporBitis.isBiggerOrEqualValue(filter.start),
      );
    if (scoped) {
      query.where(db.raporKayitTable.personelId.isIn(eligibleIds));
    }
    final reportRows = await query.get();
    final result = <int, Set<String>>{};
    for (final row in reportRows) {
      final r = row.readTable(db.raporKayitTable);
      final start = DateTime.tryParse(r.raporBaslangic);
      final end = DateTime.tryParse(r.raporBitis);
      if (start == null || end == null) continue;
      for (var d = DateTime(start.year, start.month, start.day);
          !d.isAfter(end);
          d = DateTime(d.year, d.month, d.day + 1)) {
        final dateStr = '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';
        if (dateStr.compareTo(filter.start) >= 0 &&
            dateStr.compareTo(filter.end) <= 0) {
          result.putIfAbsent(r.personelId, () => {}).add(dateStr);
        }
      }
    }
    return result;
  }

  Future<int> _currentHeadcount(int? scope, int? selectedTeam) async {
    final personnel = db.personelTable;
    final count = personnel.id.count();
    final query = db.selectOnly(personnel)..addColumns([count]);
    query.where(personnel.aktif.equals(true) & personnel.isDemo.equals(false));
    if (scope != null) query.where(personnel.timId.equals(scope));
    if (selectedTeam != null) query.where(personnel.timId.equals(selectedTeam));
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<List<TypedResult>> _rows(AnalyticsFilter filter) {
    final start = analyticsDate(filter.start);
    final prevDate = DateTime(start.year, start.month, start.day - 1);
    final previous = '${prevDate.year.toString().padLeft(4, '0')}-'
        '${prevDate.month.toString().padLeft(2, '0')}-'
        '${prevDate.day.toString().padLeft(2, '0')}';
    return (db.select(db.faaliyetPersonelAtamaTable).join([
      innerJoin(
        db.gunlukFaaliyetTable,
        db.gunlukFaaliyetTable.id.equalsExp(
          db.faaliyetPersonelAtamaTable.faaliyetId,
        ),
      ),
      innerJoin(
        db.personelTable,
        db.personelTable.id.equalsExp(
          db.faaliyetPersonelAtamaTable.personelId,
        ),
      ),
    ])
          ..where(
            db.gunlukFaaliyetTable.tarih.isBetweenValues(previous, filter.end) &
                db.personelTable.isDemo.equals(false) &
                db.faaliyetPersonelAtamaTable.durum.equals(filter.status),
          ))
        .get();
  }

  TeamAnalytics _aggregate(
    List<TypedResult> rows,
    AnalyticsFilter filter,
    Map<int, String> names,
    int? scope,
    bool isAdmin, {
    required List<AnalyticsRosterPerson> roster,
    required int headcount,
    required DateTime headcountAsOf,
    required AnalyticsDutyResolver dutyResolver,
    Map<int, Set<String>> reportLeaves = const {},
  }) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final entries = <AnalyticsEntry>[];
    final unknown = <AnalyticsEntry>[];
    final availableDuties = <String>{};
    final seen = <(int, int, int?, String, String)>{};
    final activities = <(String, String), Set<int>>{};
    final leaveDatesByPerson = <int, Set<String>>{
      for (final item in reportLeaves.entries) item.key: {...item.value},
    };
    var duplicates = 0;
    for (final row in rows) {
      final a = row.readTable(db.faaliyetPersonelAtamaTable);
      final f = row.readTable(db.gunlukFaaliyetTable);
      final p = row.readTable(db.personelTable);
      final duty = dutyResolver.resolve(
        duty: a.gorevVeyaIzin,
        activityName: f.faaliyetAdi,
      );
      if (scope != null && a.gorevTimId != scope) continue;
      if (filter.teamId != null && a.gorevTimId != filter.teamId) continue;
      final dates = DutyCoverage.coveredDates(startDate: f.tarih, duty: duty)
          .where((d) =>
              d.compareTo(filter.start) >= 0 && d.compareTo(filter.end) <= 0)
          .toList();
      if (dates.isEmpty) continue;
      if (!DutyOrLeaveType.isOperationalDuty(duty)) {
        leaveDatesByPerson.putIfAbsent(p.id, () => {}).addAll(dates);
        continue;
      }
      availableDuties.add(duty);
      if (filter.duty != null && duty != analyticsDutyLabel(filter.duty!)) {
        continue;
      }
      if (!seen.add((f.id, p.id, a.gorevTimId, duty, a.durum))) {
        duplicates++;
        continue;
      }
      final entry = AnalyticsEntry(
        activityId: f.id,
        activityName: f.faaliyetAdi,
        sourceDate: f.tarih,
        personnelId: p.id,
        personnelName: p.adSoyad,
        rank: p.rutbe,
        sortOrder: p.sortOrder,
        teamId: a.gorevTimId,
        teamName:
            names[a.gorevTimId] ?? a.gorevTimAdi ?? l10n.commonUnknownTeam,
        duty: duty,
        status: a.durum,
        coveredDates: dates,
      );
      if (a.gorevTimId == null) {
        if (isAdmin) {
          if (a.gorevTimAdi == l10n.commonOutsideTeam) {
            entries.add(entry);
            activities
                .putIfAbsent(
                  (f.tarih, f.faaliyetAdi.trim().toUpperCase()),
                  () => {},
                )
                .add(f.id);
          } else {
            unknown.add(entry);
          }
        }
        continue;
      }
      names.putIfAbsent(a.gorevTimId!, () => entry.teamName);
      entries.add(entry);
      activities
          .putIfAbsent((f.tarih, f.faaliyetAdi.trim().toUpperCase()), () => {})
          .add(f.id);
    }
    entries.sort(_compare);
    unknown.sort(_compare);
    return TeamAnalytics(
      filter: filter,
      entries: entries,
      unknownEntries: unknown,
      rosterPersonnel: roster,
      teams: names,
      currentHeadcount: headcount,
      headcountAsOf: headcountAsOf,
      availableDuties: availableDuties,
      duplicateAssignments: duplicates,
      possibleDuplicateActivities:
          activities.values.fold(0, (n, ids) => n + ids.length - 1),
      leaveDaysByPersonnel: {
        for (final item in leaveDatesByPerson.entries)
          item.key: item.value.length,
      },
    );
  }

  int _compare(AnalyticsEntry a, AnalyticsEntry b) {
    final date = b.sourceDate.compareTo(a.sourceDate);
    if (date != 0) return date;
    final activity = a.activityId.compareTo(b.activityId);
    return activity != 0 ? activity : a.personnelId.compareTo(b.personnelId);
  }
}
