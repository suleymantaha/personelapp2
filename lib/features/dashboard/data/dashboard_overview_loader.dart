import 'dart:ui' show Locale;
import 'package:intl/intl.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/app_backup_service.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/analytics/data/team_analytics_repository.dart';
import 'package:personelapp2/features/analytics/domain/period_duty_ledger.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardOverviewLoader {
  const DashboardOverviewLoader(this.db);

  final AppDatabase db;
  static final _isoFmt = DateFormat('yyyy-MM-dd');

  Future<DashboardOverviewData> load({
    required UserSessionState? session,
    required DateTime now,
    int? authorizedTeamId,
    bool readDeviceStorage = true,
  }) async {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final todayDate = DateTime(now.year, now.month, now.day);
    final tomorrowDate = DateTime(now.year, now.month, now.day + 1);
    final todayIso = _isoFmt.format(todayDate);
    final tomorrowIso = _isoFmt.format(tomorrowDate);
    final isAdmin = session?.isAdmin ?? false;
    final teamScope = isAdmin ? null : authorizedTeamId;

    final allSquads = await db.select(db.timTable).get();
    final squadNames = {for (final s in allSquads) s.id: s.timAdi};

    final allPersonnel = await (db.select(db.personelTable)
          ..where((p) => p.aktif.equals(true)))
        .get();
    final scopedPersonnel = teamScope == null
        ? allPersonnel
        : allPersonnel.where((p) => p.timId == teamScope).toList();
    final scopedPersonnelIds = {for (final p in scopedPersonnel) p.id};

    final allActivities = await db.select(db.gunlukFaaliyetTable).get();
    final allAssignments = await db.select(db.faaliyetPersonelAtamaTable).get();
    final allReports = await db.select(db.raporKayitTable).get();

    final assignmentsByActivity = <int, List<FaaliyetPersonelAtamaTableData>>{};
    final totalActiveAssignmentsByActivity = <int, int>{};
    for (final row in allAssignments) {
      if (row.durum == AssignmentStatus.reddedildi) continue;
      totalActiveAssignmentsByActivity.update(
        row.faaliyetId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      if (teamScope != null &&
          row.gorevTimId != teamScope &&
          !scopedPersonnelIds.contains(row.personelId)) {
        continue;
      }
      assignmentsByActivity.putIfAbsent(row.faaliyetId, () => []).add(row);
    }

    final todayPlan = _buildDayPlan(
      date: todayDate,
      dateIso: todayIso,
      activities: allActivities,
      assignmentsByActivity: assignmentsByActivity,
      totalActiveAssignmentsByActivity: totalActiveAssignmentsByActivity,
      teamScope: teamScope,
      reports: allReports,
      scopedPersonnel: scopedPersonnel,
      expectedReferences: const [],
    );

    final referenceCards = _resolveTomorrowReferences(
      todayPlan: todayPlan,
      allActivities: allActivities,
      assignmentsByActivity: assignmentsByActivity,
      todayDate: todayDate,
      l10n: l10n,
    );

    final tomorrowPlan = _buildDayPlan(
      date: tomorrowDate,
      dateIso: tomorrowIso,
      activities: allActivities,
      assignmentsByActivity: assignmentsByActivity,
      totalActiveAssignmentsByActivity: totalActiveAssignmentsByActivity,
      teamScope: teamScope,
      reports: allReports,
      scopedPersonnel: scopedPersonnel,
      expectedReferences: referenceCards,
    );

    int? balanceScore;
    String? balanceLabel;
    int? matrixFillPercent;
    if (session != null) {
      final monthStart = _isoFmt.format(DateTime(now.year, now.month, 1));
      final monthEnd = _isoFmt.format(DateTime(now.year, now.month + 1, 0));
      try {
        final analytics = await TeamAnalyticsRepository(db).load(
          AnalyticsFilter(start: monthStart, end: monthEnd),
          session,
        );
        final ledger = PeriodDutyLedger.fromAnalytics(analytics);
        if (ledger.rosterCount > 0 && ledger.totalXDays > 0) {
          balanceScore = ledger.balanceScore;
          balanceLabel = ledger.balanceLabel;
        }
        if (ledger.totalDays > 0) {
          final elapsed = now.day.clamp(1, ledger.totalDays);
          matrixFillPercent =
              ((ledger.recordedDays / elapsed) * 100).round().clamp(0, 100);
        }
      } on Object {
        // Keep dashboard resilient if analytics calculation fails.
      }
    }

    int temgundrapOpCount = 0;
    bool? temgundrapIsDraft;
    DateTime? lastBackupAt;
    if (readDeviceStorage) {
      try {
        final docs = await TemgundrapRepository().getAll();
        final todayDocs = docs.where((d) =>
            d.date.year == todayDate.year &&
            d.date.month == todayDate.month &&
            d.date.day == todayDate.day);
        if (todayDocs.isNotEmpty) {
          final latest = todayDocs.reduce(
            (a, b) => a.updatedAt.isAfter(b.updatedAt) ? a : b,
          );
          temgundrapOpCount = latest.operations.length;
          temgundrapIsDraft = latest.isDraft;
        }
      } on Object {
        // SharedPreferences unavailable in isolated tests.
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        final rawIso = prefs.getString(AppBackupService.lastBackupIsoPrefKey);
        if (rawIso != null && rawIso.isNotEmpty) {
          lastBackupAt = DateTime.tryParse(rawIso);
        }
      } on Object {
        // Ignore preference read errors.
      }
    }

    return DashboardOverviewData(
      isLoaded: true,
      activePersonnelCount: scopedPersonnel.length,
      squadCount: teamScope == null ? allSquads.length : 1,
      squadNames: squadNames,
      today: todayPlan,
      tomorrow: tomorrowPlan,
      matrixFillPercent: matrixFillPercent,
      balanceScore: balanceScore,
      balanceLabel: balanceLabel,
      temgundrapOpCount: temgundrapOpCount,
      temgundrapIsDraft: temgundrapIsDraft,
      lastBackupAt: lastBackupAt,
      asOf: now,
    );
  }

  DashboardDayPlan _buildDayPlan({
    required DateTime date,
    required String dateIso,
    required List<GunlukFaaliyetTableData> activities,
    required Map<int, List<FaaliyetPersonelAtamaTableData>>
        assignmentsByActivity,
    required Map<int, int> totalActiveAssignmentsByActivity,
    required int? teamScope,
    required List<RaporKayitTableData> reports,
    required List<PersonelTableData> scopedPersonnel,
    required List<({String title, int? copySourceId})> expectedReferences,
  }) {
    final dayActivities = activities
        .where((a) => a.tarih == dateIso)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    final assignedDutyPeople = <int>{};
    final leaveOrReportPeople = <int>{};
    final items = <DashboardDayCardItem>[];

    for (final act in dayActivities) {
      final rows = assignmentsByActivity[act.id] ?? const [];
      final rawCount = totalActiveAssignmentsByActivity[act.id] ?? 0;
      final people = <int>{};
      var hasOperationalDuty = false;
      for (final row in rows) {
        people.add(row.personelId);
        if (!DutyOrLeaveType.isOperationalDuty(row.gorevVeyaIzin)) {
          leaveOrReportPeople.add(row.personelId);
        } else {
          assignedDutyPeople.add(row.personelId);
          hasOperationalDuty = true;
        }
      }
      final isVisibleEmptyCard = teamScope == null && rawCount == 0;
      if (hasOperationalDuty || isVisibleEmptyCard) {
        items.add(DashboardDayCardItem(
          activityId: act.id,
          title: act.faaliyetAdi,
          personnelCount: people.length,
        ));
      }
    }

    final visibleActiveCardCount = items.length;

    for (final report in reports) {
      if (report.raporBaslangic.compareTo(dateIso) <= 0 &&
          report.raporBitis.compareTo(dateIso) >= 0) {
        leaveOrReportPeople.add(report.personelId);
      }
    }

    final existingNorms = {
      for (final item in items) _normTitle(item.title),
    };
    for (final refCard in expectedReferences) {
      if (!existingNorms.contains(_normTitle(refCard.title))) {
        items.add(DashboardDayCardItem(
          title: refCard.title,
          personnelCount: 0,
          copySourceActivityId: refCard.copySourceId,
        ));
      }
    }

    final covered = {...assignedDutyPeople, ...leaveOrReportPeople};
    final unassigned = scopedPersonnel
        .where((p) => !covered.contains(p.id))
        .toList(growable: false);

    return DashboardDayPlan(
      date: date,
      dateIso: dateIso,
      cards: List.unmodifiable(items),
      activeCardCount: visibleActiveCardCount,
      assignedCount: assignedDutyPeople.length,
      leaveReportCount: leaveOrReportPeople.length,
      unassignedPersonnel: List.unmodifiable(unassigned),
    );
  }

  List<({String title, int? copySourceId})> _resolveTomorrowReferences({
    required DashboardDayPlan todayPlan,
    required List<GunlukFaaliyetTableData> allActivities,
    required Map<int, List<FaaliyetPersonelAtamaTableData>>
        assignmentsByActivity,
    required DateTime todayDate,
    required AppLocalizations l10n,
  }) {
    final todayOperational =
        todayPlan.cards.where((c) => !c.isMissing).toList();
    if (todayOperational.isNotEmpty) {
      return [
        for (final c in todayOperational.take(4))
          (title: c.title, copySourceId: c.activityId),
      ];
    }

    final weekAgoIso = _isoFmt.format(
      DateTime(todayDate.year, todayDate.month, todayDate.day - 7),
    );
    final counts = <String, int>{};
    final displayByNorm = <String, String>{};
    for (final act in allActivities) {
      if (act.tarih.compareTo(weekAgoIso) < 0) continue;
      final rows = assignmentsByActivity[act.id] ?? const [];
      if (rows.isNotEmpty &&
          rows.every((r) => !DutyOrLeaveType.isOperationalDuty(r.gorevVeyaIzin))) {
        continue;
      }
      final norm = _normTitle(act.faaliyetAdi);
      counts[norm] = (counts[norm] ?? 0) + 1;
      displayByNorm[norm] = act.faaliyetAdi;
    }
    if (counts.isNotEmpty) {
      final top = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return [
        for (final e in top.take(4))
          (title: displayByNorm[e.key]!, copySourceId: null),
      ];
    }

    return [
      (title: l10n.dashboardDefaultCardNobet, copySourceId: null),
      (title: l10n.dashboardDefaultCardHeybet, copySourceId: null),
      (title: l10n.dashboardDefaultCardHazirKita, copySourceId: null),
      (title: l10n.dashboardDefaultCardMeti, copySourceId: null),
    ];
  }

  static String _normTitle(String value) =>
      TurkishStringNormalizer.foldAscii(value).replaceAll(RegExp(r'\s+'), ' ').trim();
}
