import 'dart:math' as math;
import 'dart:ui' show Locale;
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'period_duty_ledger_models.dart';
import 'team_analytics.dart';

const int kBalanceScoreGood = 75;
const int kBalanceScoreModerate = 50;
const int kTeamAboveAvgThresholdPct = 10;
const int kStreakAnomalyMinDays = 4;
const double kZeroDutyMinUnitAvg = 3.0;
const int kHighLeaveTeamMinDays = 5;

/// Computes the longest streak of consecutive calendar days in [dates].
int computeMaxConsecutiveDays(Set<String> dates) {
  if (dates.isEmpty) return 0;
  final sorted = dates.map(analyticsDate).toList()..sort();
  var best = 1;
  var current = 1;
  for (var i = 1; i < sorted.length; i++) {
    final cur = sorted[i];
    final prev = sorted[i - 1];
    final diff = DateTime.utc(cur.year, cur.month, cur.day)
        .difference(DateTime.utc(prev.year, prev.month, prev.day))
        .inDays;
    if (diff == 1) {
      current++;
      if (current > best) best = current;
    } else if (diff > 1) {
      current = 1;
    }
  }
  return best;
}

/// Computes a 0-100 workload fairness score across personnel.
int computeLedgerBalanceScore(List<LedgerPersonRow> personnel) =>
    _fairnessFromValues(personnel.map((p) => p.xDays.toDouble()).toList());

int _fairnessFromValues(List<double> values) {
  if (values.length <= 1) return 100;
  final mean = values.reduce((a, b) => a + b) / values.length;
  if (mean <= 0) return 100;
  final variance =
      values.fold<double>(0, (sum, v) => sum + math.pow(v - mean, 2)) /
          values.length;
  final cv = math.sqrt(variance) / mean;
  return ((1.0 - cv.clamp(0.0, 1.0)) * 100).round().clamp(0, 100);
}

String balanceScoreLabel(int score) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  if (score >= kBalanceScoreGood) return l10n.analyticsBalanceBalanced;
  if (score >= kBalanceScoreModerate) return l10n.analyticsBalanceModerate;
  return l10n.analyticsBalanceUnbalanced;
}

List<String> buildLedgerAnomalies({
  required List<LedgerTeamRow> teams,
  required List<LedgerPersonRow> personnel,
  required double unitAverageX,
}) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final result = <String>[];
  final populatedTeams = teams.where((t) => t.rosterCount > 0).toList();
  if (populatedTeams.length >= 2 && unitAverageX > 0) {
    final sortedTeams = List<LedgerTeamRow>.from(populatedTeams)
      ..sort((a, b) => b.averageXPerPerson.compareTo(a.averageXPerPerson));
    final busiest = sortedTeams.first;
    final diffPct =
        (((busiest.averageXPerPerson - unitAverageX) / unitAverageX) * 100)
            .round();
    if (diffPct >= kTeamAboveAvgThresholdPct) {
      result.add(l10n.analyticsInsightTeamAboveAvg(busiest.teamName, diffPct));
    }
  }
  if (personnel.isNotEmpty) {
    final longest = personnel.reduce(
      (a, b) => a.maxConsecutiveXDays >= b.maxConsecutiveXDays ? a : b,
    );
    if (longest.maxConsecutiveXDays >= kStreakAnomalyMinDays) {
      result.add(
        l10n.analyticsInsightConsecutiveX(
          longest.maxConsecutiveXDays,
          _shortName(longest.personnelName),
        ),
      );
    }
  }
  final zeroCount = personnel.where((p) => p.isZeroDuty).length;
  if (zeroCount > 0 && unitAverageX >= kZeroDutyMinUnitAvg) {
    result.add(l10n.analyticsInsightZeroDutyPersonnel(zeroCount));
  }
  final highLeaveTeams =
      populatedTeams.where((t) => t.leaveDays >= kHighLeaveTeamMinDays).toList()
    ..sort((a, b) => b.leaveDays.compareTo(a.leaveDays));
  if (highLeaveTeams.isNotEmpty) {
    final t = highLeaveTeams.first;
    final effPct = (t.effectiveRate * 100).round();
    result.add(
      l10n.analyticsInsightHighLeaveTeam(t.teamName, t.leaveDays, effPct),
    );
  }
  return List.unmodifiable(result);
}

String _shortName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.length <= 2) return fullName.trim();
  return '${parts[parts.length - 2]} ${parts.last}';
}
