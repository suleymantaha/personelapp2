import 'dart:math' as math;
import 'dart:ui' show Locale;
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'period_duty_ledger_aggregator.dart';
import 'period_duty_ledger_builder.dart';
import 'period_duty_ledger_models.dart';
import 'team_analytics.dart';
import 'x_day_insights.dart';

export 'period_duty_ledger_models.dart';

/// Canonical single-source analytics ledger built on (Period Roster × Calendar Day).
/// Powers UI tabs, Matrix X tracking, 16:9 PDF, and Excel exports identically.
class PeriodDutyLedger {
  factory PeriodDutyLedger.fromAnalytics(
    TeamAnalytics data, {
    DutyScaleFilter scaleFilter = DutyScaleFilter.all,
  }) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final start = data.filter.start;
    final end = data.filter.end;
    final startD = analyticsDate(start);
    final endD = analyticsDate(end);
    final totalDays = DateTime.utc(endD.year, endD.month, endD.day)
            .difference(DateTime.utc(startD.year, startD.month, startD.day))
            .inDays +
        1;

    final rosterById = PeriodDutyLedgerBuilder.resolvePeriodRoster(
      data,
      start,
      end,
    );
    final teamRosterIds = <int, Set<int>>{};
    for (final p in rosterById.values) {
      if (p.teamId != null) {
        teamRosterIds.putIfAbsent(p.teamId!, () => {}).add(p.personnelId);
      }
    }

    final allOccurrences = PeriodDutyLedgerBuilder.buildOccurrences(
      data: data,
      scaleFilter: scaleFilter,
      teamRosterIds: teamRosterIds,
      start: start,
      end: end,
    );

    final recordedDays = <String>{};
    final personDates = <int, Set<String>>{
      for (final pid in rosterById.keys) pid: <String>{},
    };
    final personTeamDates = <int, Set<String>>{};
    final personIndivDates = <int, Set<String>>{};
    final personDutyDates = <int, Map<String, Set<String>>>{};
    final personOccKeys = <int, Set<(int, String)>>{};
    final teamPersonDates = <int, Map<int, Set<String>>>{
      for (final e in teamRosterIds.entries)
        e.key: {for (final pid in e.value) pid: <String>{}},
    };
    final teamActiveDates = <int, Set<String>>{};
    final teamScaleCells = <int, Set<(int, String)>>{};
    final teamIndivCells = <int, Set<(int, String)>>{};
    final teamDutyCells = <int, Map<String, List<LedgerOccurrence>>>{};
    final dutyOccs = <String, List<LedgerOccurrence>>{};
    final dutyPersonDates = <String, Set<(int, String)>>{};
    final dutyActiveDates = <String, Set<String>>{};
    final dutyPeople = <String, Set<int>>{};
    final dutyTeams = <String, Set<int>>{};

    for (final occ in allOccurrences) {
      final inPeriodSource =
          !occ.isCarriedFromBeforePeriod && occ.sourceDate.compareTo(end) <= 0;
      recordedDays.addAll(occ.coveredDates);
      dutyOccs.putIfAbsent(occ.duty, () => []).add(occ);
      dutyActiveDates.putIfAbsent(occ.duty, () => {}).addAll(occ.coveredDates);
      if (occ.teamId != null) {
        teamActiveDates
            .putIfAbsent(occ.teamId!, () => {})
            .addAll(occ.coveredDates);
        teamDutyCells
            .putIfAbsent(occ.teamId!, () => {})
            .putIfAbsent(occ.duty, () => [])
            .add(occ);
        dutyTeams.putIfAbsent(occ.duty, () => {}).add(occ.teamId!);
      }
      for (final entry in occ.entries) {
        final dates = entry.coveredDates
            .where((d) => d.compareTo(start) >= 0 && d.compareTo(end) <= 0)
            .toList(growable: false);
        if (dates.isEmpty) continue;
        final pid = entry.personnelId;
        personDates.putIfAbsent(pid, () => {}).addAll(dates);
        (occ.scale == DutyScale.team
                ? personTeamDates.putIfAbsent(pid, () => {})
                : personIndivDates.putIfAbsent(pid, () => {}))
            .addAll(dates);
        personDutyDates
            .putIfAbsent(pid, () => {})
            .putIfAbsent(occ.duty, () => {})
            .addAll(dates);
        if (inPeriodSource) {
          personOccKeys
              .putIfAbsent(pid, () => {})
              .add((occ.activityId, occ.duty));
        }
        if (occ.teamId != null) {
          final tid = occ.teamId!;
          teamPersonDates
              .putIfAbsent(tid, () => {})
              .putIfAbsent(pid, () => {})
              .addAll(dates);
          final set = occ.scale == DutyScale.team
              ? teamScaleCells.putIfAbsent(tid, () => {})
              : teamIndivCells.putIfAbsent(tid, () => {});
          for (final d in dates) {
            set.add((pid, d));
          }
        }
        dutyPeople.putIfAbsent(occ.duty, () => {}).add(pid);
        final dpd = dutyPersonDates.putIfAbsent(occ.duty, () => {});
        for (final d in dates) {
          dpd.add((pid, d));
        }
      }
    }

    final personRows = PeriodDutyLedgerBuilder.buildPersonRows(
      rosterById: rosterById,
      personDates: personDates,
      personTeamDates: personTeamDates,
      personIndivDates: personIndivDates,
      personDutyDates: personDutyDates,
      personOccKeys: personOccKeys,
      leaveDaysByPersonnel: data.leaveDaysByPersonnel,
      totalDays: totalDays,
    );

    final personById = {for (final p in personRows) p.personnelId: p};
    final visibleTeamIds = data.sortTeamIds({
      ...data.teams.keys.where(
        (id) => data.filter.teamId == null || data.filter.teamId == id,
      ),
      ...data.orderedTeamIds,
      ...teamRosterIds.keys,
    });

    final teamRows = [
      for (final tid in visibleTeamIds)
        PeriodDutyLedgerAggregator.buildTeamRow(
          tid: tid,
          teamName: data.teams[tid] ?? l10n.analyticsTeamFallbackName(tid),
          perPersonDates: teamPersonDates[tid] ?? const {},
          activeDates: teamActiveDates[tid] ?? const {},
          teamXCells: teamScaleCells[tid] ?? const {},
          indivXCells: teamIndivCells[tid] ?? const {},
          occsByDuty: teamDutyCells[tid] ?? const {},
          personById: personById,
          totalDays: totalDays,
        ),
    ];

    final dutyCols = [
      for (final entry in dutyOccs.entries)
        PeriodDutyLedgerAggregator.buildDutyColumn(
          duty: entry.key,
          occs: entry.value,
          xDays: dutyPersonDates[entry.key]?.length ?? 0,
          activeDays: dutyActiveDates[entry.key]?.length ?? 0,
          uniquePersonnel: dutyPeople[entry.key]?.length ?? 0,
          teamCount: dutyTeams[entry.key]?.length ?? 0,
        ),
    ]..sort((a, b) {
        final byX = b.totalXDays.compareTo(a.totalXDays);
        if (byX != 0) return byX;
        final byOcc = b.occurrences.compareTo(a.occurrences);
        return byOcc != 0 ? byOcc : a.duty.compareTo(b.duty);
      });

    final totalX = personRows.fold<int>(0, (s, p) => s + p.xDays);
    final totalLeaves = personRows.fold<int>(0, (s, p) => s + p.leaveDays);
    final unitAvg = personRows.isEmpty ? 0.0 : totalX / personRows.length;
    final inPeriodOccs =
        allOccurrences.where((o) => !o.isCarriedFromBeforePeriod).toList();

    return PeriodDutyLedger._(
      start: start,
      end: end,
      scaleFilter: scaleFilter,
      totalDays: totalDays,
      recordedDays: recordedDays.length,
      totalXDays: totalX,
      totalLeaveDays: totalLeaves,
      rosterCount: personRows.length,
      activePersonnelCount: personRows.where((p) => p.xDays > 0).length,
      zeroDutyCount: personRows.where((p) => p.xDays == 0).length,
      currentHeadcount: data.currentHeadcount,
      teamOccurrenceCount:
          inPeriodOccs.where((o) => o.scale == DutyScale.team).length,
      individualOccurrenceCount:
          inPeriodOccs.where((o) => o.scale == DutyScale.individual).length,
      unitAverageX: unitAvg,
      balanceScore: computeLedgerBalanceScore(personRows),
      effectiveRate: personRows.isEmpty
          ? 0.0
          : (totalX / math.max(1, personRows.length * totalDays - totalLeaves))
              .clamp(0.0, 1.0),
      anomalies: buildLedgerAnomalies(
        teams: teamRows,
        personnel: personRows,
        unitAverageX: unitAvg,
      ),
      teams: teamRows,
      duties: dutyCols,
      personnel: personRows,
      occurrences: allOccurrences,
    );
  }

  PeriodDutyLedger._({
    required this.start,
    required this.end,
    required this.scaleFilter,
    required this.totalDays,
    required this.recordedDays,
    required this.totalXDays,
    required this.totalLeaveDays,
    required this.rosterCount,
    required this.activePersonnelCount,
    required this.zeroDutyCount,
    required this.currentHeadcount,
    required this.teamOccurrenceCount,
    required this.individualOccurrenceCount,
    required this.unitAverageX,
    required this.balanceScore,
    required this.effectiveRate,
    required List<String> anomalies,
    required List<LedgerTeamRow> teams,
    required List<LedgerDutyColumn> duties,
    required List<LedgerPersonRow> personnel,
    required List<LedgerOccurrence> occurrences,
  })  : anomalies = List.unmodifiable(anomalies),
        teams = List.unmodifiable(teams),
        duties = List.unmodifiable(duties),
        personnel = List.unmodifiable(personnel),
        occurrences = List.unmodifiable(occurrences);

  final String start, end;
  final DutyScaleFilter scaleFilter;
  final int totalDays, recordedDays, totalXDays, totalLeaveDays;
  final int rosterCount, activePersonnelCount, zeroDutyCount;
  final int? currentHeadcount;
  final int teamOccurrenceCount, individualOccurrenceCount;
  final double unitAverageX, effectiveRate;
  final int balanceScore;
  final List<String> anomalies;
  final List<LedgerTeamRow> teams;
  final List<LedgerDutyColumn> duties;
  final List<LedgerPersonRow> personnel;
  final List<LedgerOccurrence> occurrences;

  int get totalOccurrences => teamOccurrenceCount + individualOccurrenceCount;
  String get balanceLabel => balanceScoreLabel(balanceScore);
  String? get topDuty => duties.isEmpty ? null : duties.first.duty;

  double get minTeamAverageX {
    final populated = teams.where((t) => t.rosterCount > 0).toList();
    return populated.isEmpty
        ? 0.0
        : populated.map((t) => t.averageXPerPerson).reduce(math.min);
  }

  double get maxTeamAverageX {
    final populated = teams.where((t) => t.rosterCount > 0).toList();
    return populated.isEmpty
        ? 0.0
        : populated.map((t) => t.averageXPerPerson).reduce(math.max);
  }

  LedgerTeamRow? teamById(int id) {
    for (final t in teams) {
      if (t.teamId == id) return t;
    }
    return null;
  }
}
