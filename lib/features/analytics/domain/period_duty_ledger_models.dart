import 'dart:math' as math;
import 'team_analytics.dart';

/// Operational scale of a single activity+team+duty occurrence.
enum DutyScale {
  /// Whole-squad or core-squad deployment (>= 3 members, or >= 2 members
  /// representing >= 40% of the squad's period roster).
  team,

  /// Single-person or 2-person individual detail / guard / escort duty.
  individual,
}

enum DutyScaleFilter {
  all,
  teamOnly,
  individualOnly;

  bool matches(DutyScale scale) => switch (this) {
        DutyScaleFilter.all => true,
        DutyScaleFilter.teamOnly => scale == DutyScale.team,
        DutyScaleFilter.individualOnly => scale == DutyScale.individual,
      };
}

class LedgerOccurrence {
  LedgerOccurrence({
    required this.activityId,
    required this.activityName,
    required this.sourceDate,
    required this.teamId,
    required this.teamName,
    required this.duty,
    required this.scale,
    required this.isCarriedFromBeforePeriod,
    required List<String> coveredDates,
    required List<AnalyticsEntry> entries,
  })  : coveredDates = List.unmodifiable(coveredDates),
        entries = List.unmodifiable(entries);

  final int activityId;
  final String activityName;
  final String sourceDate;
  final int? teamId;
  final String teamName;
  final String duty;
  final DutyScale scale;
  final bool isCarriedFromBeforePeriod;
  final List<String> coveredDates;
  final List<AnalyticsEntry> entries;

  int get participantCount =>
      entries.map((e) => e.personnelId).toSet().length;

  int get xDays {
    final cells = <(int, String)>{};
    for (final entry in entries) {
      for (final d in coveredDates) {
        if (entry.coveredDates.contains(d)) {
          cells.add((entry.personnelId, d));
        }
      }
    }
    return cells.length;
  }
}

class LedgerCell {
  LedgerCell({
    required this.teamId,
    required this.teamName,
    required this.duty,
    required this.xDays,
    required this.occurrences,
    required this.teamOccurrences,
    required this.individualOccurrences,
    required this.uniquePersonnel,
    required List<LedgerOccurrence> occurrenceList,
  }) : occurrenceList = List.unmodifiable(occurrenceList);

  final int? teamId;
  final String teamName;
  final String duty;
  final int xDays;
  final int occurrences;
  final int teamOccurrences;
  final int individualOccurrences;
  final int uniquePersonnel;
  final List<LedgerOccurrence> occurrenceList;
}

class LedgerDutyColumn {
  const LedgerDutyColumn({
    required this.duty,
    required this.totalXDays,
    required this.occurrences,
    required this.teamOccurrences,
    required this.individualOccurrences,
    required this.uniquePersonnel,
    required this.teamCount,
    required this.activeDays,
  });

  final String duty;
  final int totalXDays;
  final int occurrences;
  final int teamOccurrences;
  final int individualOccurrences;
  final int uniquePersonnel;
  final int teamCount;
  final int activeDays;
}

class LedgerPersonRow {
  LedgerPersonRow({
    required this.personnelId,
    required this.personnelName,
    required this.rank,
    required this.teamId,
    required this.teamName,
    required this.xDays,
    required this.teamDutyXDays,
    required this.individualDutyXDays,
    required this.leaveDays,
    required this.totalPeriodDays,
    required this.maxConsecutiveXDays,
    required this.occurrenceCount,
    required Map<String, int> dutyXDays,
    this.sortOrder,
  }) : dutyXDays = Map.unmodifiable(dutyXDays);

  final int personnelId;
  final String personnelName;
  final String rank;
  final int? sortOrder;
  final int? teamId;
  final String teamName;
  final int xDays;
  final int teamDutyXDays;
  final int individualDutyXDays;
  final int leaveDays;
  final int totalPeriodDays;
  final int maxConsecutiveXDays;
  final int occurrenceCount;
  final Map<String, int> dutyXDays;

  bool get isZeroDuty => xDays == 0;
  int get rawAvailableDays => math.max(0, totalPeriodDays - leaveDays);
  int get availableDays => math.max(1, totalPeriodDays - leaveDays);
  double get effectiveRate => (xDays / availableDays).clamp(0.0, 1.0);
}

class LedgerTeamRow {
  LedgerTeamRow({
    required this.teamId,
    required this.teamName,
    required this.rosterCount,
    required this.activePersonnelCount,
    required this.zeroDutyCount,
    required this.leaveDays,
    required this.totalPeriodDays,
    required this.activeDays,
    required this.totalXDays,
    required this.teamDutyXDays,
    required this.individualDutyXDays,
    required this.teamOccurrenceCount,
    required this.individualOccurrenceCount,
    required this.minX,
    required this.maxX,
    required Map<String, int> dutyXDays,
    required Map<String, LedgerCell> cellsByDuty,
  })  : dutyXDays = Map.unmodifiable(dutyXDays),
        cellsByDuty = Map.unmodifiable(cellsByDuty);

  final int teamId;
  final String teamName;
  final int rosterCount;
  final int activePersonnelCount;
  final int zeroDutyCount;
  final int leaveDays;
  final int totalPeriodDays;
  final int activeDays;
  final int totalXDays;
  final int teamDutyXDays;
  final int individualDutyXDays;
  final int teamOccurrenceCount;
  final int individualOccurrenceCount;
  final int minX;
  final int maxX;
  final Map<String, int> dutyXDays;
  final Map<String, LedgerCell> cellsByDuty;

  int get totalOccurrences => teamOccurrenceCount + individualOccurrenceCount;

  double get averageXPerPerson =>
      rosterCount == 0 ? 0.0 : totalXDays / rosterCount;

  double get effectiveRate {
    if (rosterCount == 0) return 0.0;
    final available = math.max(1, rosterCount * totalPeriodDays - leaveDays);
    return (totalXDays / available).clamp(0.0, 1.0);
  }
}
