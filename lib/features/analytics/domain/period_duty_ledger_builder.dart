import 'dart:math' as math;
import 'monthly_analytics_rows.dart';
import 'period_duty_ledger_aggregator.dart';
import 'period_duty_ledger_models.dart';
import 'team_analytics.dart';
import 'x_day_insights.dart';

class PeriodDutyLedgerBuilder {
  const PeriodDutyLedgerBuilder._();

  static Map<int, AnalyticsRosterPerson> resolvePeriodRoster(
    TeamAnalytics data,
    String start,
    String end,
  ) {
    final rosterById = <int, AnalyticsRosterPerson>{
      for (final p in data.rosterPersonnel) p.personnelId: p,
    };
    for (final entry in data.entries) {
      if (!entry.coveredDates.any(
        (d) => d.compareTo(start) >= 0 && d.compareTo(end) <= 0,
      )) {
        continue;
      }
      rosterById.putIfAbsent(
        entry.personnelId,
        () => AnalyticsRosterPerson(
          personnelId: entry.personnelId,
          personnelName: entry.personnelName,
          rank: entry.rank,
          sortOrder: entry.sortOrder,
          teamId: entry.teamId,
          teamName: entry.teamId == null
              ? entry.teamName
              : (data.teams[entry.teamId] ?? entry.teamName),
        ),
      );
    }
    return rosterById;
  }

  static List<LedgerOccurrence> buildOccurrences({
    required TeamAnalytics data,
    required DutyScaleFilter scaleFilter,
    required Map<int, Set<int>> teamRosterIds,
    required String start,
    required String end,
  }) {
    final groupedOcc = <(int, int?, String), List<AnalyticsEntry>>{};
    for (final entry in data.entries) {
      if (!entry.coveredDates.any(
        (d) => d.compareTo(start) >= 0 && d.compareTo(end) <= 0,
      )) {
        continue;
      }
      groupedOcc
          .putIfAbsent(
            (entry.activityId, entry.teamId, analyticsDutyLabel(entry.duty)),
            () => [],
          )
          .add(entry);
    }

    final result = <LedgerOccurrence>[];
    for (final item in groupedOcc.entries) {
      final (_, teamId, duty) = item.key;
      final group = item.value;
      final first = group.first;
      final scale = PeriodDutyLedgerAggregator.classifyScale(
        teamId: teamId,
        participants: group.map((e) => e.personnelId).toSet().length,
        teamRosterSize:
            teamId == null ? 0 : (teamRosterIds[teamId]?.length ?? 0),
      );
      if (!scaleFilter.matches(scale)) continue;
      final coveredSorted = <String>{
        for (final e in group)
          for (final d in e.coveredDates)
            if (d.compareTo(start) >= 0 && d.compareTo(end) <= 0) d,
      }.toList()
        ..sort();
      result.add(
        LedgerOccurrence(
          activityId: first.activityId,
          activityName: first.activityName,
          sourceDate: first.sourceDate,
          teamId: teamId,
          teamName: teamId == null
              ? first.teamName
              : (data.teams[teamId] ?? first.teamName),
          duty: duty,
          scale: scale,
          isCarriedFromBeforePeriod: first.sourceDate.compareTo(start) < 0,
          coveredDates: coveredSorted,
          entries: group,
        ),
      );
    }
    result.sort((a, b) {
      final byDate = b.sourceDate.compareTo(a.sourceDate);
      return byDate != 0 ? byDate : a.activityId.compareTo(b.activityId);
    });
    return result;
  }

  static List<LedgerPersonRow> buildPersonRows({
    required Map<int, AnalyticsRosterPerson> rosterById,
    required Map<int, Set<String>> personDates,
    required Map<int, Set<String>> personTeamDates,
    required Map<int, Set<String>> personIndivDates,
    required Map<int, Map<String, Set<String>>> personDutyDates,
    required Map<int, Set<(int, String)>> personOccKeys,
    required Map<int, int> leaveDaysByPersonnel,
    required int totalDays,
  }) {
    final rows = [
      for (final pid in rosterById.keys)
        LedgerPersonRow(
          personnelId: pid,
          personnelName: rosterById[pid]!.personnelName,
          rank: rosterById[pid]!.rank,
          sortOrder: rosterById[pid]!.sortOrder,
          teamId: rosterById[pid]!.teamId,
          teamName: rosterById[pid]!.teamName,
          xDays: personDates[pid]?.length ?? 0,
          teamDutyXDays: personTeamDates[pid]?.length ?? 0,
          individualDutyXDays: personIndivDates[pid]?.length ?? 0,
          leaveDays: math.min(
            math.max(0, totalDays - (personDates[pid]?.length ?? 0)),
            leaveDaysByPersonnel[pid] ?? 0,
          ),
          totalPeriodDays: totalDays,
          maxConsecutiveXDays:
              computeMaxConsecutiveDays(personDates[pid] ?? const {}),
          occurrenceCount: personOccKeys[pid]?.length ?? 0,
          dutyXDays: PeriodDutyLedgerAggregator.sortedCountMap(
            personDutyDates[pid] ?? const {},
          ),
        ),
    ];
    rows.sort((a, b) {
      final byX = b.xDays.compareTo(a.xDays);
      if (byX != 0) return byX;
      final byOcc = b.occurrenceCount.compareTo(a.occurrenceCount);
      return byOcc != 0 ? byOcc : a.personnelName.compareTo(b.personnelName);
    });
    return rows;
  }
}
