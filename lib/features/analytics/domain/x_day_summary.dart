import 'monthly_analytics_rows.dart';
import 'team_analytics.dart';

class PersonnelXRow {
  PersonnelXRow({
    required this.personnelId,
    required this.personnelName,
    required this.teamId,
    required this.teamName,
    required this.xDays,
    required this.taskCount,
    required Map<String, int> dutyDays,
  }) : dutyDays = Map.unmodifiable(dutyDays);

  final int personnelId;
  final String personnelName;
  final int? teamId;
  final String teamName;
  final int xDays;
  final int taskCount;
  final Map<String, int> dutyDays;
}

class TeamXRow {
  TeamXRow({
    required this.teamId,
    required this.teamName,
    required this.totalXDays,
    required this.activeDays,
    required this.taskCount,
    required this.uniquePersonnel,
    required Map<String, int> dutyTaskCounts,
  }) : dutyTaskCounts = Map.unmodifiable(dutyTaskCounts);

  final int teamId;
  final String teamName;
  final int totalXDays;
  final int activeDays;
  final int taskCount;
  final int uniquePersonnel;
  final Map<String, int> dutyTaskCounts;

  double get averageXPerPerson =>
      uniquePersonnel == 0 ? 0 : totalXDays / uniquePersonnel;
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

/// Unified, matrix-consistent summary of net X days, executed tasks, and team
/// workload for the selected period.
class AnalyticsExecutiveSummary {
  factory AnalyticsExecutiveSummary.fromAnalytics(TeamAnalytics data) {
    final start = data.filter.start;
    final end = data.filter.end;
    final totalDays =
        analyticsDate(end).difference(analyticsDate(start)).inDays + 1;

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
    final teamPersonDates = <int, Set<(int, String)>>{};
    final teamTasks = <int, Set<(int, String)>>{};
    final teamPeople = <int, Set<int>>{};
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

      recordedDaysSet.addAll(dates);
      allTasks.add(taskKey);
      for (final d in dates) {
        allPersonDates.add((entry.personnelId, d));
      }

      personNames[entry.personnelId] = entry.personnelName;
      personTeamId.putIfAbsent(entry.personnelId, () => entry.teamId);
      personTeamName.putIfAbsent(
        entry.personnelId,
        () => entry.teamId == null
            ? entry.teamName
            : (data.teams[entry.teamId] ?? entry.teamName),
      );
      personDates.putIfAbsent(entry.personnelId, () => {}).addAll(dates);
      personTasks.putIfAbsent(entry.personnelId, () => {}).add(taskKey);
      personDutyDates
          .putIfAbsent(entry.personnelId, () => {})
          .putIfAbsent(duty, () => {})
          .addAll(dates);

      final tid = entry.teamId;
      if (tid != null) {
        teamDates.putIfAbsent(tid, () => {}).addAll(dates);
        teamPeople.putIfAbsent(tid, () => {}).add(entry.personnelId);
        teamTasks.putIfAbsent(tid, () => {}).add(taskKey);
        teamDutyTasks
            .putIfAbsent(tid, () => {})
            .putIfAbsent(duty, () => {})
            .add(entry.activityId);
        final tpd = teamPersonDates.putIfAbsent(tid, () => {});
        for (final d in dates) {
          tpd.add((entry.personnelId, d));
        }
        dutyTeams.putIfAbsent(duty, () => {}).add(tid);
      }

      dutyTasks.putIfAbsent(duty, () => {}).add(entry.activityId);
      dutyDates.putIfAbsent(duty, () => {}).addAll(dates);
      dutyPeople.putIfAbsent(duty, () => {}).add(entry.personnelId);
      final dpd = dutyPersonDates.putIfAbsent(duty, () => {});
      for (final d in dates) {
        dpd.add((entry.personnelId, d));
      }
    }

    final personnelRows = [
      for (final id in personDates.keys)
        PersonnelXRow(
          personnelId: id,
          personnelName: personNames[id] ?? '#$id',
          teamId: personTeamId[id],
          teamName: personTeamName[id] ?? 'Timi bilinmiyor',
          xDays: personDates[id]!.length,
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
        TeamXRow(
          teamId: tid,
          teamName: data.teams[tid] ?? 'Tim #$tid',
          totalXDays: teamPersonDates[tid]?.length ?? 0,
          activeDays: teamDates[tid]?.length ?? 0,
          taskCount: teamTasks[tid]?.length ?? 0,
          uniquePersonnel: teamPeople[tid]?.length ?? 0,
          dutyTaskCounts: _sortedCountMap(teamDutyTasks[tid] ?? const {}),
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

    return AnalyticsExecutiveSummary._(
      start: start,
      end: end,
      totalDays: totalDays,
      recordedDays: recordedDaysSet.length,
      totalXDays: allPersonDates.length,
      totalTasks: allTasks.length,
      uniquePersonnel: personDates.length,
      currentHeadcount: data.currentHeadcount,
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
    required List<TeamXRow> teams,
    required List<PersonnelXRow> personnel,
    required List<DutySummaryRow> duties,
  })  : teams = List.unmodifiable(teams),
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
  final List<TeamXRow> teams;
  final List<PersonnelXRow> personnel;
  final List<DutySummaryRow> duties;

  double get averageXPerPerson =>
      uniquePersonnel == 0 ? 0 : totalXDays / uniquePersonnel;

  String? get topDuty => duties.isEmpty ? null : duties.first.duty;

  TeamXRow? teamById(int id) {
    for (final team in teams) {
      if (team.teamId == id) return team;
    }
    return null;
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
