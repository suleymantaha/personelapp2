import 'dart:math' as math;
import 'dart:ui' show Locale;
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'monthly_analytics_rows.dart';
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
  }) : dutyDays = Map.unmodifiable(dutyDays);

  final int personnelId;
  final String personnelName;
  final int? teamId;
  final String teamName;
  final int xDays;
  final int leaveDays;
  final int totalPeriodDays;
  final int maxConsecutiveXDays;
  final int taskCount;
  final Map<String, int> dutyDays;

  int get availableDays => math.max(1, totalPeriodDays - leaveDays);

  /// Ratio of net X days to available (non-leave) days, clamped to [0, 1].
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
  }) : dutyTaskCounts = Map.unmodifiable(dutyTaskCounts);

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
  final Map<String, int> dutyTaskCounts;

  double get averageXPerPerson =>
      uniquePersonnel == 0 ? 0 : totalXDays / uniquePersonnel;

  double get effectiveRate {
    if (uniquePersonnel == 0) return 0;
    final available =
        math.max(1, uniquePersonnel * totalPeriodDays - leaveDays);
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

  final String duty;
  final int taskCount;
  final int totalXDays;
  final int activeDays;
  final int uniquePersonnel;
  final int teamCount;
}

class AnalyticsExecutiveSummary {
  factory AnalyticsExecutiveSummary.fromAnalytics(TeamAnalytics data) {
    final start = data.filter.start;
    final end = data.filter.end;
    final startD = analyticsDate(start);
    final endD = analyticsDate(end);
    final totalDays = DateTime.utc(endD.year, endD.month, endD.day)
            .difference(DateTime.utc(startD.year, startD.month, startD.day))
            .inDays +
        1;

    final recordedDaysSet = <String>{};
    final allTasks = <(int, String)>{};
    final allPersonDates = <(int, String)>{};

    final personNames = <int, String>{};
    final personTeamId = <int, int?>{};
    final personTeamName = <int, String>{};
    final personDates = <int, Set<String>>{};
    final personTasks = <int, Set<(int, String)>>{};
    final personDutyDates = <int, Map<String, Set<String>>>{};

    final teamDates = <int, Set<String>>{};
    final teamPersonDates = <int, Map<int, Set<String>>>{};
    final teamTasks = <int, Set<(int, String)>>{};
    final teamDutyTasks = <int, Map<String, Set<int>>>{};

    final dutyTasks = <String, Set<int>>{};
    final dutyPersonDates = <String, Set<(int, String)>>{};
    final dutyDates = <String, Set<String>>{};
    final dutyPeople = <String, Set<int>>{};
    final dutyTeams = <String, Set<int>>{};

    for (final entry in data.entries) {
      final dates = entry.coveredDates
          .where((d) => d.compareTo(start) >= 0 && d.compareTo(end) <= 0)
          .toList(growable: false);
      if (dates.isEmpty) continue;
      final duty = analyticsDutyLabel(entry.duty);
      final taskKey = (entry.activityId, duty);
      final inPeriod = entry.sourceDate.compareTo(start) >= 0 && entry.sourceDate.compareTo(end) <= 0;

      recordedDaysSet.addAll(dates);
      if (inPeriod) allTasks.add(taskKey);
      for (final d in dates) { allPersonDates.add((entry.personnelId, d)); }

      personNames[entry.personnelId] = entry.personnelName;
      personTeamId.putIfAbsent(entry.personnelId, () => entry.teamId);
      personTeamName.putIfAbsent(
        entry.personnelId,
        () => entry.teamId == null ? entry.teamName : (data.teams[entry.teamId] ?? entry.teamName),
      );
      personDates.putIfAbsent(entry.personnelId, () => {}).addAll(dates);
      if (inPeriod) personTasks.putIfAbsent(entry.personnelId, () => {}).add(taskKey);
      personDutyDates.putIfAbsent(entry.personnelId, () => {}).putIfAbsent(duty, () => {}).addAll(dates);

      final tid = entry.teamId;
      if (tid != null) {
        teamDates.putIfAbsent(tid, () => {}).addAll(dates);
        if (inPeriod) {
          teamTasks.putIfAbsent(tid, () => {}).add(taskKey);
          teamDutyTasks.putIfAbsent(tid, () => {}).putIfAbsent(duty, () => {}).add(entry.activityId);
        }
        teamPersonDates.putIfAbsent(tid, () => {}).putIfAbsent(entry.personnelId, () => {}).addAll(dates);
        dutyTeams.putIfAbsent(duty, () => {}).add(tid);
      }

      final dutyTaskSet = dutyTasks.putIfAbsent(duty, () => {});
      if (inPeriod) dutyTaskSet.add(entry.activityId);
      dutyDates.putIfAbsent(duty, () => {}).addAll(dates);
      dutyPeople.putIfAbsent(duty, () => {}).add(entry.personnelId);
      final dpd = dutyPersonDates.putIfAbsent(duty, () => {});
      for (final d in dates) {
        dpd.add((entry.personnelId, d));
      }
    }

    final l10n = lookupAppLocalizations(const Locale('tr'));
    final personnelRows = [
      for (final id in personDates.keys)
        PersonnelXRow(
          personnelId: id,
          personnelName: personNames[id] ?? '#$id',
          teamId: personTeamId[id],
          teamName: personTeamName[id] ?? l10n.commonUnknownTeam,
          xDays: personDates[id]!.length,
          leaveDays: data.leaveDaysByPersonnel[id] ?? 0,
          totalPeriodDays: totalDays,
          maxConsecutiveXDays: computeMaxConsecutiveDays(personDates[id]!),
          taskCount: personTasks[id]?.length ?? 0,
          dutyDays: _sortedCountMap(personDutyDates[id] ?? const {}),
        ),
    ]..sort((a, b) {
        final byX = b.xDays.compareTo(a.xDays);
        if (byX != 0) return byX;
        final byTask = b.taskCount.compareTo(a.taskCount);
        return byTask != 0 ? byTask : a.personnelName.compareTo(b.personnelName);
      });

    final teamRows = [
      for (final tid in data.orderedTeamIds)
        _buildTeamRow(
          tid: tid,
          name: data.teams[tid] ?? l10n.analyticsTeamFallbackName(tid),
          perPersonDates: teamPersonDates[tid] ?? const {},
          activeDates: teamDates[tid] ?? const {},
          tasks: teamTasks[tid] ?? const {},
          dutyTasks: teamDutyTasks[tid] ?? const {},
          leaveDaysByPerson: data.leaveDaysByPersonnel,
          personPrimaryTeamId: personTeamId,
          totalDays: totalDays,
        ),
    ];

    final dutyRows = [
      for (final duty in dutyTasks.keys)
        DutySummaryRow(
          duty: duty,
          taskCount: dutyTasks[duty]!.length,
          totalXDays: dutyPersonDates[duty]?.length ?? 0,
          activeDays: dutyDates[duty]?.length ?? 0,
          uniquePersonnel: dutyPeople[duty]?.length ?? 0,
          teamCount: dutyTeams[duty]?.length ?? 0,
        ),
    ]..sort((a, b) {
        final byTask = b.taskCount.compareTo(a.taskCount);
        if (byTask != 0) return byTask;
        final byX = b.totalXDays.compareTo(a.totalXDays);
        return byX != 0 ? byX : a.duty.compareTo(b.duty);
      });

    final avgX =
        personDates.isEmpty ? 0.0 : allPersonDates.length / personDates.length;
    final balance = computeBalanceScore(personnelRows);
    final totalLeaves = personnelRows.fold<int>(0, (s, p) => s + p.leaveDays);
    final effRate = personnelRows.isEmpty
        ? 0.0
        : (allPersonDates.length /
                math.max(1, personnelRows.length * totalDays - totalLeaves))
            .clamp(0.0, 1.0);

    return AnalyticsExecutiveSummary._(
      start: start,
      end: end,
      totalDays: totalDays,
      recordedDays: recordedDaysSet.length,
      totalXDays: allPersonDates.length,
      totalTasks: allTasks.length,
      uniquePersonnel: personDates.length,
      currentHeadcount: data.currentHeadcount,
      balanceScore: balance,
      effectiveRate: effRate,
      insights: buildExecutiveInsights(
        teams: teamRows,
        personnel: personnelRows,
        unitAverageX: avgX,
      ),
      teams: teamRows,
      personnel: personnelRows,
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
  final int? currentHeadcount;
  final int balanceScore;
  final double effectiveRate;
  final List<String> insights;
  final List<TeamXRow> teams;
  final List<PersonnelXRow> personnel;
  final List<DutySummaryRow> duties;

  String get balanceLabel => balanceScoreLabel(balanceScore);

  double get averageXPerPerson =>
      uniquePersonnel == 0 ? 0 : totalXDays / uniquePersonnel;

  String? get topDuty => duties.isEmpty ? null : duties.first.duty;

  TeamXRow? teamById(int id) {
    for (final team in teams) {
      if (team.teamId == id) return team;
    }
    return null;
  }

  static TeamXRow _buildTeamRow({
    required int tid,
    required String name,
    required Map<int, Set<String>> perPersonDates,
    required Set<String> activeDates,
    required Set<(int, String)> tasks,
    required Map<String, Set<int>> dutyTasks,
    required Map<int, int> leaveDaysByPerson,
    required Map<int, int?> personPrimaryTeamId,
    required int totalDays,
  }) {
    final counts = perPersonDates.values.map((s) => s.length).toList();
    final totalX = counts.fold<int>(0, (s, c) => s + c);
    final minX = counts.isEmpty ? 0 : counts.reduce(math.min);
    final maxX = counts.isEmpty ? 0 : counts.reduce(math.max);
    final teamLeaves = perPersonDates.keys
        .where((pid) => personPrimaryTeamId[pid] == tid)
        .fold<int>(0, (s, pid) => s + (leaveDaysByPerson[pid] ?? 0));
    return TeamXRow(
      teamId: tid,
      teamName: name,
      totalXDays: totalX,
      minX: minX,
      maxX: maxX,
      leaveDays: teamLeaves,
      totalPeriodDays: totalDays,
      activeDays: activeDates.length,
      taskCount: tasks.length,
      uniquePersonnel: perPersonDates.length,
      dutyTaskCounts: _sortedCountMap(dutyTasks),
    );
  }

  static Map<String, int> _sortedCountMap(Map<String, Set<Object>> source) {
    final items = source.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.length.compareTo(a.value.length);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return {for (final item in items) item.key: item.value.length};
  }
}
