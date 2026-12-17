import 'dart:math' as math;
import 'period_duty_ledger.dart';
import 'team_analytics.dart';
import 'x_day_insights.dart';

class PersonnelXRow {
  PersonnelXRow({
    required this.personnelId,
    required this.personnelName,
    required this.teamId,
    required this.teamName,
    required this.xDays,
    required this.leaveDays,
    required this.totalPeriodDays,
    required this.maxConsecutiveXDays,
    required this.taskCount,
    required Map<String, int> dutyDays,
    this.rank = '',
    this.sortOrder,
    this.teamDutyXDays = 0,
    this.individualDutyXDays = 0,
  }) : dutyDays = Map.unmodifiable(dutyDays);

  factory PersonnelXRow.fromLedger(LedgerPersonRow row) => PersonnelXRow(
        personnelId: row.personnelId,
        personnelName: row.personnelName,
        rank: row.rank,
        sortOrder: row.sortOrder,
        teamId: row.teamId,
        teamName: row.teamName,
        xDays: row.xDays,
        teamDutyXDays: row.teamDutyXDays,
        individualDutyXDays: row.individualDutyXDays,
        leaveDays: row.leaveDays,
        totalPeriodDays: row.totalPeriodDays,
        maxConsecutiveXDays: row.maxConsecutiveXDays,
        taskCount: row.occurrenceCount,
        dutyDays: row.dutyXDays,
      );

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
  final int taskCount;
  final Map<String, int> dutyDays;

  int get availableDays => math.max(1, totalPeriodDays - leaveDays);
  double get effectiveRate => (xDays / availableDays).clamp(0.0, 1.0);
}

class TeamXRow {
  TeamXRow({
    required this.teamId,
    required this.teamName,
    required this.totalXDays,
    required this.minX,
    required this.maxX,
    required this.leaveDays,
    required this.totalPeriodDays,
    required this.activeDays,
    required this.taskCount,
    required this.uniquePersonnel,
    required Map<String, int> dutyTaskCounts,
    int? rosterCount,
  })  : rosterCount = rosterCount ?? uniquePersonnel,
        dutyTaskCounts = Map.unmodifiable(dutyTaskCounts);

  factory TeamXRow.fromLedger(LedgerTeamRow row) => TeamXRow(
        teamId: row.teamId,
        teamName: row.teamName,
        totalXDays: row.totalXDays,
        minX: row.minX,
        maxX: row.maxX,
        leaveDays: row.leaveDays,
        totalPeriodDays: row.totalPeriodDays,
        activeDays: row.activeDays,
        taskCount: row.totalOccurrences,
        uniquePersonnel: row.activePersonnelCount,
        rosterCount: row.rosterCount,
        dutyTaskCounts: {
          for (final entry in row.cellsByDuty.entries)
            entry.key: entry.value.occurrences,
        },
      );

  final int teamId;
  final String teamName;
  final int totalXDays;
  final int minX;
  final int maxX;
  final int leaveDays;
  final int totalPeriodDays;
  final int activeDays;
  final int taskCount;
  final int uniquePersonnel;
  final int rosterCount;
  final Map<String, int> dutyTaskCounts;

  double get averageXPerPerson =>
      rosterCount == 0 ? 0.0 : totalXDays / rosterCount;

  double get effectiveRate {
    if (rosterCount == 0) return 0.0;
    final available = math.max(1, rosterCount * totalPeriodDays - leaveDays);
    return (totalXDays / available).clamp(0.0, 1.0);
  }
}

class DutySummaryRow {
  const DutySummaryRow({
    required this.duty,
    required this.taskCount,
    required this.totalXDays,
    required this.activeDays,
    required this.uniquePersonnel,
    required this.teamCount,
  });

  factory DutySummaryRow.fromLedger(LedgerDutyColumn col) => DutySummaryRow(
        duty: col.duty,
        taskCount: col.occurrences,
        totalXDays: col.totalXDays,
        activeDays: col.activeDays,
        uniquePersonnel: col.uniquePersonnel,
        teamCount: col.teamCount,
      );

  final String duty;
  final int taskCount;
  final int totalXDays;
  final int activeDays;
  final int uniquePersonnel;
  final int teamCount;
}

/// Executive summary projection backed directly by [PeriodDutyLedger] so
/// Matrix X tab, PDF briefing, Excel sheets, and Analytics never diverge.
class AnalyticsExecutiveSummary {
  factory AnalyticsExecutiveSummary.fromAnalytics(TeamAnalytics data) =>
      AnalyticsExecutiveSummary.fromLedger(
        PeriodDutyLedger.fromAnalytics(data),
      );

  factory AnalyticsExecutiveSummary.fromLedger(PeriodDutyLedger ledger) {
    final activeTasks = <(int, String)>{
      for (final o in ledger.occurrences)
        if (!o.isCarriedFromBeforePeriod) (o.activityId, o.duty),
    };
    final dutyRows = [
      for (final d in ledger.duties) DutySummaryRow.fromLedger(d),
    ]..sort((a, b) {
        final byTask = b.taskCount.compareTo(a.taskCount);
        if (byTask != 0) return byTask;
        final byX = b.totalXDays.compareTo(a.totalXDays);
        return byX != 0 ? byX : a.duty.compareTo(b.duty);
      });

    return AnalyticsExecutiveSummary._(
      start: ledger.start,
      end: ledger.end,
      totalDays: ledger.totalDays,
      recordedDays: ledger.recordedDays,
      totalXDays: ledger.totalXDays,
      totalTasks: activeTasks.length,
      uniquePersonnel: ledger.activePersonnelCount,
      rosterCount: ledger.rosterCount,
      currentHeadcount: ledger.currentHeadcount,
      balanceScore: ledger.balanceScore,
      effectiveRate: ledger.effectiveRate,
      insights: ledger.anomalies,
      teams: [
        for (final t in ledger.teams)
          if (t.rosterCount > 0 || t.totalXDays > 0) TeamXRow.fromLedger(t),
      ],
      personnel: [
        for (final p in ledger.personnel) PersonnelXRow.fromLedger(p),
      ],
      duties: dutyRows,
    );
  }

  AnalyticsExecutiveSummary._({
    required this.start,
    required this.end,
    required this.totalDays,
    required this.recordedDays,
    required this.totalXDays,
    required this.totalTasks,
    required this.uniquePersonnel,
    required this.rosterCount,
    required this.currentHeadcount,
    required this.balanceScore,
    required this.effectiveRate,
    required List<String> insights,
    required List<TeamXRow> teams,
    required List<PersonnelXRow> personnel,
    required List<DutySummaryRow> duties,
  })  : insights = List.unmodifiable(insights),
        teams = List.unmodifiable(teams),
        personnel = List.unmodifiable(personnel),
        duties = List.unmodifiable(duties);

  final String start;
  final String end;
  final int totalDays;
  final int recordedDays;
  final int totalXDays;
  final int totalTasks;
  final int uniquePersonnel;
  final int rosterCount;
  final int? currentHeadcount;
  final int balanceScore;
  final double effectiveRate;
  final List<String> insights;
  final List<TeamXRow> teams;
  final List<PersonnelXRow> personnel;
  final List<DutySummaryRow> duties;

  String get balanceLabel => balanceScoreLabel(balanceScore);

  double get averageXPerPerson =>
      rosterCount == 0 ? 0.0 : totalXDays / rosterCount;

  String? get topDuty => duties.isEmpty ? null : duties.first.duty;

  TeamXRow? teamById(int id) {
    for (final team in teams) {
      if (team.teamId == id) return team;
    }
    return null;
  }
}
