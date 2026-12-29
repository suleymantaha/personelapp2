import 'package:personelapp2/core/database/database.dart';

/// A single daily activity card summary shown in the dashboard top hero card.
/// When [activityId] is null, the card represents an expected template for
/// tomorrow that has not been created yet (`+ Gir` reminder state).
class DashboardDayCardItem {
  const DashboardDayCardItem({
    required this.title,
    required this.personnelCount,
    this.activityId,
    this.copySourceActivityId,
  });

  final int? activityId;
  final String title;
  final int personnelCount;
  final int? copySourceActivityId;

  bool get isMissing => activityId == null;
}

class DashboardDayPlan {
  const DashboardDayPlan({
    required this.date,
    required this.dateIso,
    required this.cards,
    required this.activeCardCount,
    required this.assignedCount,
    required this.leaveReportCount,
    required this.unassignedPersonnel,
  });

  final DateTime date;
  final String dateIso;
  final List<DashboardDayCardItem> cards;
  final int activeCardCount;
  final int assignedCount;
  final int leaveReportCount;
  final List<PersonelTableData> unassignedPersonnel;

  int get missingCount => cards.where((c) => c.isMissing).length;
}

class ClipboardRosterHint {
  const ClipboardRosterHint({
    required this.rawText,
    required this.fingerprint,
    required this.lineCount,
  });

  final String rawText;
  final String fingerprint;
  final int lineCount;
}

class DashboardOverviewData {
  const DashboardOverviewData({
    required this.isLoaded,
    required this.activePersonnelCount,
    required this.squadCount,
    required this.today,
    required this.tomorrow,
    required this.squadNames,
    this.matrixFillPercent,
    this.balanceScore,
    this.balanceLabel,
    this.temgundrapOpCount = 0,
    this.temgundrapIsDraft,
    this.lastBackupAt,
    this.asOf,
  });

  static const int backupFreshnessDays = 7;

  factory DashboardOverviewData.placeholder(DateTime now) {
    final todayDate = DateTime(now.year, now.month, now.day);
    final tomorrowDate = DateTime(now.year, now.month, now.day + 1);
    String iso(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    return DashboardOverviewData(
      isLoaded: false,
      activePersonnelCount: 0,
      squadCount: 0,
      squadNames: const {},
      asOf: now,
      today: DashboardDayPlan(
        date: todayDate,
        dateIso: iso(todayDate),
        cards: const [],
        activeCardCount: 0,
        assignedCount: 0,
        leaveReportCount: 0,
        unassignedPersonnel: const [],
      ),
      tomorrow: DashboardDayPlan(
        date: tomorrowDate,
        dateIso: iso(tomorrowDate),
        cards: const [],
        activeCardCount: 0,
        assignedCount: 0,
        leaveReportCount: 0,
        unassignedPersonnel: const [],
      ),
    );
  }

  final bool isLoaded;
  final int activePersonnelCount;
  final int squadCount;
  final Map<int, String> squadNames;
  final DashboardDayPlan today;
  final DashboardDayPlan tomorrow;
  final int? matrixFillPercent;
  final int? balanceScore;
  final String? balanceLabel;
  final int temgundrapOpCount;
  final bool? temgundrapIsDraft;
  final DateTime? lastBackupAt;
  final DateTime? asOf;

  /// Automatically focuses tomorrow when today already has active cards and
  /// tomorrow still has expected cards waiting to be entered.
  bool get autoFocusTomorrow =>
      today.activeCardCount > 0 && tomorrow.missingCount > 0;

  bool get isBackupRecent {
    final stamp = lastBackupAt;
    if (stamp == null) return false;
    final reference = asOf ?? DateTime.now();
    final delta = reference.difference(stamp);
    return !delta.isNegative && delta.inDays <= backupFreshnessDays;
  }
}
