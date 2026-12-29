import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'period_duty_ledger.dart';
import 'team_analytics.dart';

/// Threshold at or above which a person is considered close to the 20-X ceiling.
const int kNear20XThreshold = 18;
const int kStreakWarningThreshold = 4;
const double kRecommendationAvgTolerance = 0.05;
const int kNoDutyRestScore = 9999;

class SquadCommandSnapshot {
  const SquadCommandSnapshot({
    required this.teamId,
    required this.rosterCount,
    required this.availableCount,
    required this.near20XCount,
    required this.streak4PlusCount,
    required this.lastActiveDate,
    required this.lastDuty,
    required this.restDays,
  });

  final int teamId;
  final int rosterCount;
  final int availableCount;
  final int near20XCount;
  final int streak4PlusCount;
  final String? lastActiveDate;
  final String? lastDuty;
  final int? restDays;
}

class SquadDutyRecommendation {
  const SquadDutyRecommendation({
    required this.team,
    required this.snapshot,
  });

  final LedgerTeamRow team;
  final SquadCommandSnapshot snapshot;

  int get availableCount => snapshot.availableCount;
  int get rosterCount => snapshot.rosterCount;
  int? get restDays => snapshot.restDays;
  bool get hasNoDutiesYet => snapshot.lastActiveDate == null;
}

class OutsideTeamSummary {
  OutsideTeamSummary({
    required this.personnelCount,
    required this.totalXDays,
    required this.teamDutyXDays,
    required this.individualDutyXDays,
    required List<LedgerOccurrence> occurrences,
  }) : occurrences = List.unmodifiable(occurrences);

  final int personnelCount;
  final int totalXDays;
  final int teamDutyXDays;
  final int individualDutyXDays;
  final List<LedgerOccurrence> occurrences;

  double get averageXPerPerson =>
      personnelCount == 0 ? 0.0 : totalXDays / personnelCount;
}

class CommandExceptionCounts {
  const CommandExceptionCounts({
    required this.near20XCount,
    required this.streak4PlusCount,
    required this.zeroDutyCount,
  });

  final int near20XCount;
  final int streak4PlusCount;
  final int zeroDutyCount;
}

/// Command-level decision projection built deterministically on [PeriodDutyLedger].
class AnalyticsCommandCockpit {
  factory AnalyticsCommandCockpit.fromLedger(
    PeriodDutyLedger ledger, {
    String? referenceDate,
  }) {
    final resolvedRef = _resolveReferenceDate(ledger, referenceDate);
    final refD = analyticsDate(resolvedRef);

    final membersByTeam = <int, List<LedgerPersonRow>>{};
    final outsideMembers = <LedgerPersonRow>[];
    for (final p in ledger.personnel) {
      if (p.teamId == null) {
        outsideMembers.add(p);
      } else {
        membersByTeam.putIfAbsent(p.teamId!, () => []).add(p);
      }
    }

    final occsByTeam = <int, List<LedgerOccurrence>>{};
    final outsideOccs = <LedgerOccurrence>[];
    for (final occ in ledger.occurrences) {
      if (occ.teamId == null) {
        outsideOccs.add(occ);
      } else {
        occsByTeam.putIfAbsent(occ.teamId!, () => []).add(occ);
      }
    }

    final snapshots = <int, SquadCommandSnapshot>{};
    for (final team in ledger.teams) {
      final members = membersByTeam[team.teamId] ?? const [];
      final avail = members.isEmpty
          ? team.rosterCount
          : members.where((m) => m.rawAvailableDays > 0).length;
      final near20 = members.where((m) => m.xDays >= kNear20XThreshold).length;
      final streak4 = members
          .where((m) => m.maxConsecutiveXDays >= kStreakWarningThreshold)
          .length;

      String? latestDate;
      String? latestDuty;
      DutyScale? latestScale;
      for (final occ in occsByTeam[team.teamId] ?? const <LedgerOccurrence>[]) {
        for (final d in occ.coveredDates) {
          if (d.compareTo(resolvedRef) > 0) continue;
          if (latestDate == null || d.compareTo(latestDate) > 0) {
            latestDate = d;
            latestDuty = occ.duty;
            latestScale = occ.scale;
          } else if (d == latestDate &&
              latestScale != DutyScale.team &&
              occ.scale == DutyScale.team) {
            latestDuty = occ.duty;
            latestScale = occ.scale;
          }
        }
      }

      int? restDays;
      if (latestDate != null) {
        final lastD = analyticsDate(latestDate);
        restDays = math.max(
          0,
          DateTime.utc(refD.year, refD.month, refD.day)
              .difference(DateTime.utc(lastD.year, lastD.month, lastD.day))
              .inDays,
        );
      }

      snapshots[team.teamId] = SquadCommandSnapshot(
        teamId: team.teamId,
        rosterCount: team.rosterCount,
        availableCount: avail,
        near20XCount: near20,
        streak4PlusCount: streak4,
        lastActiveDate: latestDate,
        lastDuty: latestDuty,
        restDays: restDays,
      );
    }

    final recommendation = _pickRecommendation(ledger.teams, snapshots);

    final outsideOccCells = <(int, String)>{};
    final outsideOccTeamCells = <(int, String)>{};
    final outsideOccIndivCells = <(int, String)>{};
    final outsidePeopleIds = <int>{
      for (final m in outsideMembers) m.personnelId,
    };
    for (final occ in outsideOccs) {
      for (final e in occ.entries) {
        outsidePeopleIds.add(e.personnelId);
        for (final d in occ.coveredDates) {
          if (e.coveredDates.contains(d)) {
            outsideOccCells.add((e.personnelId, d));
            (occ.scale == DutyScale.team
                    ? outsideOccTeamCells
                    : outsideOccIndivCells)
                .add((e.personnelId, d));
          }
        }
      }
    }
    final outsideMembersTotalX =
        outsideMembers.fold<int>(0, (sum, p) => sum + p.xDays);
    final outsideTotalX = outsideOccCells.isNotEmpty
        ? outsideOccCells.length
        : outsideMembersTotalX;
    final outsideTeamX = outsideOccCells.isNotEmpty
        ? outsideOccTeamCells.length
        : outsideMembers.fold<int>(0, (sum, p) => sum + p.teamDutyXDays);
    final outsideIndivX = outsideOccCells.isNotEmpty
        ? outsideOccIndivCells.length
        : outsideMembers.fold<int>(0, (sum, p) => sum + p.individualDutyXDays);
    final outsideSummary =
        (outsidePeopleIds.isEmpty && outsideOccs.isEmpty) || outsideTotalX == 0
            ? null
            : OutsideTeamSummary(
                personnelCount: outsidePeopleIds.length,
                totalXDays: outsideTotalX,
                teamDutyXDays: outsideTeamX,
                individualDutyXDays: outsideIndivX,
                occurrences: outsideOccs,
              );

    final exceptions = CommandExceptionCounts(
      near20XCount:
          ledger.personnel.where((p) => p.xDays >= kNear20XThreshold).length,
      streak4PlusCount: ledger.personnel
          .where((p) => p.maxConsecutiveXDays >= kStreakWarningThreshold)
          .length,
      zeroDutyCount: ledger.zeroDutyCount,
    );

    return AnalyticsCommandCockpit._(
      referenceDate: resolvedRef,
      snapshots: snapshots,
      recommendation: recommendation,
      outsideTeam: outsideSummary,
      exceptions: exceptions,
    );
  }

  AnalyticsCommandCockpit._({
    required this.referenceDate,
    required Map<int, SquadCommandSnapshot> snapshots,
    required this.recommendation,
    required this.outsideTeam,
    required this.exceptions,
  }) : _snapshots = Map.unmodifiable(snapshots);

  final String referenceDate;
  final Map<int, SquadCommandSnapshot> _snapshots;
  final SquadDutyRecommendation? recommendation;
  final OutsideTeamSummary? outsideTeam;
  final CommandExceptionCounts exceptions;

  SquadCommandSnapshot? snapshotForTeam(int teamId) => _snapshots[teamId];

  static String _resolveReferenceDate(
    PeriodDutyLedger ledger,
    String? explicit,
  ) {
    if (explicit != null) return explicit;
    final todayIso = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (todayIso.compareTo(ledger.start) < 0) return ledger.start;
    if (todayIso.compareTo(ledger.end) > 0) return ledger.end;
    return todayIso;
  }

  static SquadDutyRecommendation? _pickRecommendation(
    List<LedgerTeamRow> teams,
    Map<int, SquadCommandSnapshot> snapshots,
  ) {
    final populated = teams.where((t) => t.rosterCount > 0).toList();
    if (populated.length < 2) return null;

    final withAvailable = populated
        .where((t) => (snapshots[t.teamId]?.availableCount ?? 0) > 0)
        .toList();
    final pool = withAvailable.isNotEmpty ? withAvailable : populated;

    pool.sort((a, b) {
      final avgDiff = a.averageXPerPerson - b.averageXPerPerson;
      if (avgDiff.abs() > kRecommendationAvgTolerance) {
        return avgDiff < 0 ? -1 : 1;
      }
      final snapA = snapshots[a.teamId]!;
      final snapB = snapshots[b.teamId]!;
      // No duty yet (null restDays) beats numeric restDays
      final restScoreA = snapA.restDays ?? kNoDutyRestScore;
      final restScoreB = snapB.restDays ?? kNoDutyRestScore;
      if (restScoreA != restScoreB) {
        return restScoreB.compareTo(restScoreA);
      }
      if (snapA.near20XCount != snapB.near20XCount) {
        return snapA.near20XCount.compareTo(snapB.near20XCount);
      }
      return a.teamId.compareTo(b.teamId);
    });

    final chosen = pool.first;
    return SquadDutyRecommendation(
      team: chosen,
      snapshot: snapshots[chosen.teamId]!,
    );
  }
}
