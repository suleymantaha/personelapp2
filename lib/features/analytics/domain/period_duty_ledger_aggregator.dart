import 'dart:math' as math;
import 'period_duty_ledger_models.dart';

class PeriodDutyLedgerAggregator {
  const PeriodDutyLedgerAggregator._();

  static const int kTeamScaleMinParticipants = 3;
  static const double kTeamScaleMinRosterRatio = 0.40;

  static DutyScale classifyScale({
    required int? teamId,
    required int participants,
    required int teamRosterSize,
  }) {
    if (teamId == null || participants < 2) return DutyScale.individual;
    if (participants >= kTeamScaleMinParticipants) return DutyScale.team;
    if (teamRosterSize >= 2 &&
        participants / teamRosterSize >= kTeamScaleMinRosterRatio) {
      return DutyScale.team;
    }
    return DutyScale.individual;
  }

  static LedgerTeamRow buildTeamRow({
    required int tid,
    required String teamName,
    required Map<int, Set<String>> perPersonDates,
    required Set<String> activeDates,
    required Set<(int, String)> teamXCells,
    required Set<(int, String)> indivXCells,
    required Map<String, List<LedgerOccurrence>> occsByDuty,
    required Map<int, LedgerPersonRow> personById,
    required int totalDays,
  }) {
    final counts = perPersonDates.values.map((s) => s.length).toList();
    final totalX = counts.fold<int>(0, (s, c) => s + c);
    final minX = counts.isEmpty ? 0 : counts.reduce(math.min);
    final maxX = counts.isEmpty ? 0 : counts.reduce(math.max);
    final activeCount = counts.where((c) => c > 0).length;
    final zeroCount = counts.where((c) => c == 0).length;
    final leaves = perPersonDates.keys
        .where((pid) => personById[pid]?.teamId == tid)
        .fold<int>(0, (s, pid) => s + (personById[pid]?.leaveDays ?? 0));

    var teamOccCount = 0;
    var indivOccCount = 0;
    final dutyXMap = <String, int>{};
    final cells = <String, LedgerCell>{};

    for (final item in occsByDuty.entries) {
      final duty = item.key;
      final occs = item.value;
      final cellPersonDates = <(int, String)>{};
      final cellPeople = <int>{};
      var tOcc = 0;
      var iOcc = 0;
      for (final occ in occs) {
        if (!occ.isCarriedFromBeforePeriod) {
          if (occ.scale == DutyScale.team) {
            tOcc++;
          } else {
            iOcc++;
          }
        }
        for (final e in occ.entries) {
          cellPeople.add(e.personnelId);
          for (final d in occ.coveredDates) {
            if (e.coveredDates.contains(d)) {
              cellPersonDates.add((e.personnelId, d));
            }
          }
        }
      }
      teamOccCount += tOcc;
      indivOccCount += iOcc;
      dutyXMap[duty] = cellPersonDates.length;
      cells[duty] = LedgerCell(
        teamId: tid,
        teamName: teamName,
        duty: duty,
        xDays: cellPersonDates.length,
        occurrences: tOcc + iOcc,
        teamOccurrences: tOcc,
        individualOccurrences: iOcc,
        uniquePersonnel: cellPeople.length,
        occurrenceList: occs,
      );
    }

    final sortedDutyX = dutyXMap.entries.toList()
      ..sort((a, b) {
        final byX = b.value.compareTo(a.value);
        return byX != 0 ? byX : a.key.compareTo(b.key);
      });

    return LedgerTeamRow(
      teamId: tid,
      teamName: teamName,
      rosterCount: counts.length,
      activePersonnelCount: activeCount,
      zeroDutyCount: zeroCount,
      leaveDays: leaves,
      totalPeriodDays: totalDays,
      activeDays: activeDates.length,
      totalXDays: totalX,
      teamDutyXDays: teamXCells.length,
      individualDutyXDays: indivXCells.length,
      teamOccurrenceCount: teamOccCount,
      individualOccurrenceCount: indivOccCount,
      minX: minX,
      maxX: maxX,
      dutyXDays: {for (final e in sortedDutyX) e.key: e.value},
      cellsByDuty: cells,
    );
  }

  static LedgerDutyColumn buildDutyColumn({
    required String duty,
    required List<LedgerOccurrence> occs,
    required int xDays,
    required int activeDays,
    required int uniquePersonnel,
    required int teamCount,
  }) {
    final inPeriod = occs.where((o) => !o.isCarriedFromBeforePeriod).toList();
    final activityIds = inPeriod.map((o) => o.activityId).toSet();
    return LedgerDutyColumn(
      duty: duty,
      totalXDays: xDays,
      occurrences: activityIds.length,
      teamOccurrences:
          inPeriod.where((o) => o.scale == DutyScale.team).length,
      individualOccurrences:
          inPeriod.where((o) => o.scale == DutyScale.individual).length,
      uniquePersonnel: uniquePersonnel,
      teamCount: teamCount,
      activeDays: activeDays,
    );
  }

  static Map<String, int> sortedCountMap(Map<String, Set<Object>> source) {
    final items = source.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.length.compareTo(a.value.length);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return {for (final item in items) item.key: item.value.length};
  }
}
