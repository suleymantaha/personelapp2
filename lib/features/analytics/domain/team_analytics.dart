import 'dart:ui' show Locale;
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

int compareAnalyticsPersonnelOrder({
  required int idA,
  required String nameA,
  required String rankA,
  required int? sortOrderA,
  required int idB,
  required String nameB,
  required String rankB,
  required int? sortOrderB,
}) {
  if (sortOrderA != sortOrderB) {
    if (sortOrderA == null) return 1;
    if (sortOrderB == null) return -1;
    return sortOrderA.compareTo(sortOrderB);
  }
  final hasRankA = rankA.trim().isNotEmpty;
  final hasRankB = rankB.trim().isNotEmpty;
  if (hasRankA != hasRankB) return hasRankA ? -1 : 1;
  if (hasRankA && hasRankB) {
    final byRank = getRankWeight(rankA).compareTo(getRankWeight(rankB));
    if (byRank != 0) return byRank;
  }
  final byName = nameA.compareTo(nameB);
  return byName != 0 ? byName : idA.compareTo(idB);
}

DateTime analyticsDate(String value) {
  final date = DateTime.tryParse(value);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
      date == null ||
      date.toIso8601String().substring(0, 10) != value) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    throw ArgumentError.value(value, 'date', l10n.analyticsInvalidCalendarDate);
  }
  return date;
}

class AnalyticsFilter {
  AnalyticsFilter({
    required this.start,
    required this.end,
    this.teamId,
    this.duty,
    this.status = AssignmentStatus.onaylandi,
  }) {
    final startD = analyticsDate(start);
    final endD = analyticsDate(end);
    final days = DateTime.utc(endD.year, endD.month, endD.day)
        .difference(DateTime.utc(startD.year, startD.month, startD.day))
        .inDays;
    if (days < 0 || days > 365) {
      final l10n = lookupAppLocalizations(const Locale('tr'));
      throw ArgumentError(l10n.analyticsRangeMustBe1To366Days);
    }
    if (![
      AssignmentStatus.onaylandi,
      AssignmentStatus.beklemede,
      AssignmentStatus.reddedildi,
    ].contains(status)) {
      throw ArgumentError.value(status, 'status');
    }
  }

  final String start;
  final String end;
  final int? teamId;
  final String? duty;
  final String status;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsFilter &&
      start == other.start &&
      end == other.end &&
      teamId == other.teamId &&
      duty == other.duty &&
      status == other.status;

  @override
  int get hashCode => Object.hash(start, end, teamId, duty, status);
}

class AnalyticsRosterPerson {
  const AnalyticsRosterPerson({
    required this.personnelId,
    required this.personnelName,
    required this.teamId,
    required this.teamName,
    this.rank = '',
    this.sortOrder,
  });

  final int personnelId;
  final String personnelName;
  final String rank;
  final int? sortOrder;
  final int? teamId;
  final String teamName;
}

class AnalyticsEntry {
  AnalyticsEntry({
    required this.activityId,
    required this.activityName,
    required this.sourceDate,
    required this.personnelId,
    required this.personnelName,
    required this.teamId,
    required this.teamName,
    required this.duty,
    required this.status,
    required List<String> coveredDates,
    this.rank = '',
    this.sortOrder,
  }) : coveredDates = List.unmodifiable(coveredDates);

  final int activityId;
  final String activityName;
  final String sourceDate;
  final int personnelId;
  final String personnelName;
  final String rank;
  final int? sortOrder;
  final int? teamId;
  final String teamName;
  final String duty;
  final String status;
  final List<String> coveredDates;
}

class AnalyticsMetrics {
  AnalyticsMetrics(Iterable<AnalyticsEntry> entries, String start, String end) {
    final participationsSet = <(int?, String, int)>{};
    final days = <String>{};
    final people = <int>{};
    final tasks = <(int?, String, int, int)>{};
    final personDays = <(int, String)>{};
    for (final entry in entries) {
      final covered = entry.coveredDates
          .where((d) => d.compareTo(start) >= 0 && d.compareTo(end) <= 0);
      if (covered.isEmpty) continue;
      days.addAll(covered);
      people.add(entry.personnelId);
      personDays.addAll(covered.map((d) => (entry.personnelId, d)));
      if (entry.sourceDate.compareTo(start) < 0 ||
          entry.sourceDate.compareTo(end) > 0) {
        continue;
      }
      participationsSet.add((entry.teamId, entry.duty, entry.activityId));
      tasks.add((entry.teamId, entry.duty, entry.activityId, entry.personnelId));
    }
    participations = participationsSet.length;
    dutyDays = days.length;
    uniquePersonnel = people.length;
    personnelTasks = tasks.length;
    personnelDays = personDays.length;
  }

  late final int participations;
  late final int dutyDays;
  late final int uniquePersonnel;
  late final int personnelTasks;
  late final int personnelDays;
}

class AnalyticsMonth {
  const AnalyticsMonth(this.month, this.metrics);
  final String month;
  final AnalyticsMetrics metrics;
}

class TeamAnalytics {
  TeamAnalytics({
    required this.filter,
    required Iterable<AnalyticsEntry> entries,
    Iterable<AnalyticsEntry> unknownEntries = const [],
    Iterable<AnalyticsRosterPerson> rosterPersonnel = const [],
    Map<int, String> teams = const {},
    Iterable<String>? availableDuties,
    this.currentHeadcount,
    this.headcountAsOf,
    this.duplicateAssignments = 0,
    this.possibleDuplicateActivities = 0,
    Map<int, int> leaveDaysByPersonnel = const {},
  })  : entries = List.unmodifiable(entries),
        unknownEntries = List.unmodifiable(unknownEntries),
        rosterPersonnel = List.unmodifiable(rosterPersonnel),
        teams = Map.unmodifiable(teams),
        leaveDaysByPersonnel = Map.unmodifiable(leaveDaysByPersonnel),
        availableDuties = List.unmodifiable(
          (availableDuties ?? entries.map((e) => e.duty)).toSet().toList()
            ..sort(),
        );

  final AnalyticsFilter filter;
  final List<AnalyticsEntry> entries;
  final List<AnalyticsEntry> unknownEntries;
  final List<AnalyticsRosterPerson> rosterPersonnel;
  final Map<int, String> teams;
  final Map<int, int> leaveDaysByPersonnel;
  final List<String> availableDuties;
  final int? currentHeadcount;
  final DateTime? headcountAsOf;
  final int duplicateAssignments;
  final int possibleDuplicateActivities;

  List<int> sortTeamIds(Iterable<int> ids) {
    final sorted = ids.toSet().toList();
    sorted.sort((a, b) {
      final nameA = teams[a];
      final nameB = teams[b];
      if (nameA == null || nameB == null) {
        if (nameA == null && nameB == null) return a.compareTo(b);
        return nameA == null ? 1 : -1;
      }
      final weightA = MilitaryStructureHelper.getSquadOrderWeight(nameA);
      final weightB = MilitaryStructureHelper.getSquadOrderWeight(nameB);
      if (weightA != weightB) return weightA.compareTo(weightB);
      final nameOrder = nameA.compareTo(nameB);
      return nameOrder != 0 ? nameOrder : a.compareTo(b);
    });
    return sorted;
  }

  List<int> get orderedTeamIds =>
      sortTeamIds(entries.map((e) => e.teamId).whereType<int>());

  List<int> get orderedAvailableTeamIds => sortTeamIds(teams.keys);

  int get unknownTeamAssignments => unknownEntries.length;
  AnalyticsMetrics get metrics =>
      AnalyticsMetrics(entries, filter.start, filter.end);
  List<String> get duties =>
      (entries.map((e) => e.duty).toSet().toList()..sort());

  List<AnalyticsMonth> get monthly {
    final result = <AnalyticsMonth>[];
    var month = analyticsDate(filter.start);
    month = DateTime(month.year, month.month);
    final end = analyticsDate(filter.end);
    while (!month.isAfter(end)) {
      final label = '${month.year}-${month.month.toString().padLeft(2, '0')}';
      final last = DateTime(month.year, month.month + 1, 0);
      final monthStart = '$label-01';
      final monthEnd = '$label-${last.day.toString().padLeft(2, '0')}';
      result.add(
        AnalyticsMonth(
          label,
          AnalyticsMetrics(
            entries,
            monthStart.compareTo(filter.start) < 0 ? filter.start : monthStart,
            monthEnd.compareTo(filter.end) > 0 ? filter.end : monthEnd,
          ),
        ),
      );
      month = DateTime(month.year, month.month + 1);
    }
    return List.unmodifiable(result);
  }

  TeamAnalytics forTeam(int id) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    return TeamAnalytics(
      filter: filter,
      entries: entries.where((e) => e.teamId == id),
      rosterPersonnel: rosterPersonnel.where((p) => p.teamId == id),
      teams: {id: teams[id] ?? l10n.analyticsTeamFallbackName(id)},
      leaveDaysByPersonnel: leaveDaysByPersonnel,
    );
  }

  TeamAnalytics forDuty(String duty) => TeamAnalytics(
        filter: filter,
        entries: entries.where((e) => e.duty == duty),
        rosterPersonnel: rosterPersonnel,
        teams: teams,
        leaveDaysByPersonnel: leaveDaysByPersonnel,
      );
}
