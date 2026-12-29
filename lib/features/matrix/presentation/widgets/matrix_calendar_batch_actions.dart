import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_empty_card_cleanup.dart';

/// Prompts confirmation and removes all removable assignments for a dropped day.
Future<void> runMatrixCalendarDropRemove({
  required BuildContext context,
  required WidgetRef ref,
  required PersonelTableData person,
  required DateTime selectedMonth,
  required int sourceDay,
  required List<MatrixDayEntry> entries,
  required UserSessionState session,
}) async {
  final removable = entries.where((e) => e.assignmentId != null).toList();
  if (removable.isEmpty) return;
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.matrixCalendarRemoveRecordTitle),
      content: Text(
        l10n.matrixCalendarRemoveDayConfirm(
          person.adSoyad,
          sourceDay,
          selectedMonth.month,
          removable.length,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.matrixManageRemoveAction),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final repo = ref.read(activityRepositoryProvider);
  final res = await MatrixDayTransferService.batchRemove(
    repo: repo,
    entries: removable,
    session: session,
  );
  if (!context.mounted) return;
  if (res.emptiedActivityIds.isNotEmpty) {
    final namesById = {for (final e in removable) e.activityId: e.activityName};
    await promptAndDeleteEmptyActivities(
      context,
      repo: repo,
      session: session,
      emptied: res.emptiedActivityIds
          .map((id) => (activityId: id, activityName: namesById[id] ?? ''))
          .toList(),
    );
  }
  if (!context.mounted) return;
  if (res.removed > 0) {
    ref.invalidate(filteredActivitiesProvider);
    ref.invalidate(pendingAssignmentsProvider);
    AppNotifications.success(l10n.matrixCalendarRecordsRemoved(res.removed));
  } else if (res.failed > 0) {
    AppNotifications.error(l10n.matrixCalendarRemoveSingleFailed);
  }
}

/// Confirms and removes removable assignments across multiple selected days.
/// Returns `true` when the remove operation ran (so the caller resets batch mode).
Future<bool> runMatrixCalendarBatchRemove({
  required BuildContext context,
  required WidgetRef ref,
  required PersonelTableData person,
  required List<int> sortedDays,
  required Map<int, MatrixDayCell> statusByDay,
  required UserSessionState session,
  required VoidCallback onBusyStart,
}) async {
  final entries = <MatrixDayEntry>[];
  for (final d in sortedDays) {
    entries.addAll(
      (statusByDay[d]?.entries ?? const <MatrixDayEntry>[])
          .where((e) => e.assignmentId != null),
    );
  }
  if (entries.isEmpty) return false;
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.matrixCalendarBatchRemoveTitle),
      content: Text(
        l10n.matrixCalendarBatchRemoveConfirm(
          person.adSoyad,
          sortedDays.length,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.matrixManageRemoveAction),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  onBusyStart();
  final repo = ref.read(activityRepositoryProvider);
  final res = await MatrixDayTransferService.batchRemove(
    repo: repo,
    entries: entries,
    session: session,
  );
  if (!context.mounted) return true;
  if (res.emptiedActivityIds.isNotEmpty) {
    final namesById = {for (final e in entries) e.activityId: e.activityName};
    await promptAndDeleteEmptyActivities(
      context,
      repo: repo,
      session: session,
      emptied: res.emptiedActivityIds
          .map((id) => (activityId: id, activityName: namesById[id] ?? ''))
          .toList(),
    );
  }
  if (!context.mounted) return true;
  if (res.removed > 0) {
    ref.invalidate(filteredActivitiesProvider);
    ref.invalidate(pendingAssignmentsProvider);
    AppNotifications.success(
      res.failed > 0
          ? l10n.matrixCalendarRecordsRemovedPartial(res.removed, res.failed)
          : l10n.matrixCalendarRecordsRemoved(res.removed),
    );
  } else if (res.failed > 0) {
    AppNotifications.error(
      l10n.matrixCalendarRecordsRemoveFailedCount(res.failed),
    );
  }
  return true;
}

/// Assigns a duty across multiple selected days and reports aggregated results.
Future<void> runMatrixCalendarBatchAssign({
  required BuildContext context,
  required WidgetRef ref,
  required PersonelTableData person,
  required DateTime selectedMonth,
  required int daysInMonth,
  required List<int> sortedDays,
  required String duty,
  required String cardName,
  required UserSessionState session,
}) async {
  final l10n = context.l10n;
  final dates = sortedDays
      .where((d) => d >= 1 && d <= daysInMonth)
      .map((d) => DateTime(selectedMonth.year, selectedMonth.month, d))
      .toList();
  final res = await MatrixDayTransferService.batchAssign(
    repo: ref.read(activityRepositoryProvider),
    person: person,
    targetDates: dates,
    duty: duty,
    fallbackActivityName: cardName,
    session: session,
  );
  if (!context.mounted) return;
  if (res.succeeded > 0) {
    ref.invalidate(filteredActivitiesProvider);
    ref.invalidate(pendingAssignmentsProvider);
  }
  final parts = <String>[l10n.matrixCalendarAddedDaysPart(res.succeeded)];
  if (res.conflicts > 0) {
    parts.add(l10n.matrixDayConflictDaysPart(res.conflicts));
  }
  if (res.failed > 0) parts.add(l10n.matrixDayFailedDaysPart(res.failed));
  final msg = '${parts.join(', ')}.';
  if (res.succeeded > 0) {
    AppNotifications.approvalResult(msg, pendingApproval: !session.isAdmin);
  } else if (res.failed > 0 && res.conflicts == 0) {
    AppNotifications.error(l10n.matrixCalendarAddFailedSummary(msg));
  } else {
    AppNotifications.warning(msg);
  }
}
