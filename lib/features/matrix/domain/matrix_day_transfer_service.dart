import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

enum MatrixAssignOutcome { added, conflict, failed }

class MatrixTransferResult {
  const MatrixTransferResult({
    required this.outcome,
    this.errorMessage,
    this.emptiedSourceActivityId,
  });

  final MatrixAssignOutcome outcome;
  final String? errorMessage;
  final int? emptiedSourceActivityId;

  bool get isSuccess => outcome == MatrixAssignOutcome.added;
}

class MatrixBatchAssignResult {
  const MatrixBatchAssignResult({
    required this.succeeded,
    required this.conflicts,
    required this.failed,
    required this.conflictDays,
  });

  final int succeeded;
  final int conflicts;
  final int failed;
  final List<int> conflictDays;
}

class MatrixBatchRemoveResult {
  const MatrixBatchRemoveResult({
    required this.removed,
    required this.failed,
    required this.emptiedActivityIds,
  });

  final int removed;
  final int failed;
  final List<int> emptiedActivityIds;
}

class MatrixDayTransferService {
  const MatrixDayTransferService._();
  static final _dateFmt = DateFormat('yyyy-MM-dd');

  static bool canAddFor(PersonelTableData person, UserSessionState? session) {
    if (session == null || !person.aktif || person.isDemo) return false;
    if (session.isAdmin) return true;
    return session.timId != null && person.timId == session.timId;
  }

  static bool canRemoveFor(UserSessionState? session) =>
      session?.isAdmin == true;

  static Future<MatrixTransferResult> assignToDate({
    required ActivityRepository repo,
    required PersonelTableData person,
    required DateTime targetDate,
    required String duty,
    required UserSessionState session,
    int? existingActivityId,
    String? newActivityName,
    String? note,
    bool preferExistingSingleCard = false,
  }) async {
    final dateStr = _dateFmt.format(targetDate);
    final trimmedNote = note?.trim();
    final cleanNote =
        (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote;
    try {
      final existingForDate = await repo.watchAssignmentsByDate(dateStr).first;
      final alreadyOnDate = existingForDate.any(
        (row) =>
            row.personelId == person.id &&
            row.durum != AssignmentStatus.reddedildi,
      );
      if (alreadyOnDate) {
        return const MatrixTransferResult(outcome: MatrixAssignOutcome.conflict);
      }
      var activityId = existingActivityId;
      if (activityId == null) {
        final dayActivities = await repo.getActivitiesByDate(dateStr);
        if (preferExistingSingleCard && dayActivities.length == 1) {
          activityId = dayActivities.first.id;
        } else if (newActivityName != null &&
            newActivityName.trim().isNotEmpty) {
          final normalized = newActivityName.trim().toUpperCase();
          for (final act in dayActivities) {
            if (act.faaliyetAdi.trim().toUpperCase() == normalized) {
              activityId = act.id;
              break;
            }
          }
        }
      }
      if (activityId != null) {
        await repo.addSingleAssignment(
          faaliyetId: activityId,
          personelId: person.id,
          gorevVeyaIzin: duty,
          tarih: dateStr,
          taskTeamId: person.timId,
          isOutsideTeam: false,
          aciklama: cleanNote,
          actor: session,
        );
      } else {
        final name = (newActivityName == null || newActivityName.trim().isEmpty)
            ? duty.toUpperCase()
            : newActivityName.trim();
        await repo.createActivityWithAssignments(
          faaliyetAdi: name,
          tarih: dateStr,
          olusturanKullanici: session.username,
          personnelAssignments: [
            PersonnelAssignmentInput(
              personnelId: person.id,
              duty: duty,
              teamId: person.timId,
              isOutsideTeam: false,
              note: cleanNote,
            ),
          ],
          actor: session,
        );
      }
      return const MatrixTransferResult(outcome: MatrixAssignOutcome.added);
    } on AssignmentConflictException {
      return const MatrixTransferResult(outcome: MatrixAssignOutcome.conflict);
    } catch (e) {
      return MatrixTransferResult(
        outcome: MatrixAssignOutcome.failed,
        errorMessage: '$e',
      );
    }
  }

  static Future<MatrixTransferResult> transferEntry({
    required ActivityRepository repo,
    required PersonelTableData person,
    required MatrixDayEntry sourceEntry,
    required DateTime targetDate,
    required bool move,
    required UserSessionState session,
    int? targetActivityId,
    String? targetActivityName,
    String? overrideDuty,
    String? overrideNote,
    bool preferExistingSingleCard = false,
  }) async {
    final assigned = await assignToDate(
      repo: repo,
      person: person,
      targetDate: targetDate,
      duty: overrideDuty ?? sourceEntry.duty,
      session: session,
      existingActivityId: targetActivityId,
      newActivityName: targetActivityName ?? sourceEntry.activityName,
      note: overrideNote ?? sourceEntry.note,
      preferExistingSingleCard: preferExistingSingleCard,
    );
    if (!assigned.isSuccess) return assigned;

    int? emptiedId;
    if (move && canRemoveFor(session) && sourceEntry.assignmentId != null) {
      await repo.deleteAssignment(sourceEntry.assignmentId!, actor: session);
      if (await repo.countAssignmentsForActivity(sourceEntry.activityId) == 0) {
        emptiedId = sourceEntry.activityId;
      }
    }
    return MatrixTransferResult(
      outcome: MatrixAssignOutcome.added,
      emptiedSourceActivityId: emptiedId,
    );
  }

  static Future<MatrixBatchAssignResult> batchAssign({
    required ActivityRepository repo,
    required PersonelTableData person,
    required List<DateTime> targetDates,
    required String duty,
    required String fallbackActivityName,
    required UserSessionState session,
    String? note,
    bool preferExistingSingleCard = true,
  }) async {
    var succeeded = 0, conflicts = 0, failed = 0;
    final conflictDays = <int>[];
    for (final date in targetDates) {
      final res = await assignToDate(
        repo: repo,
        person: person,
        targetDate: date,
        duty: duty,
        session: session,
        newActivityName: fallbackActivityName,
        note: note,
        preferExistingSingleCard: preferExistingSingleCard,
      );
      if (res.outcome == MatrixAssignOutcome.added) {
        succeeded++;
      } else if (res.outcome == MatrixAssignOutcome.conflict) {
        conflicts++;
        conflictDays.add(date.day);
      } else {
        failed++;
      }
    }
    return MatrixBatchAssignResult(
      succeeded: succeeded,
      conflicts: conflicts,
      failed: failed,
      conflictDays: conflictDays,
    );
  }

  static Future<MatrixBatchRemoveResult> batchRemove({
    required ActivityRepository repo,
    required List<MatrixDayEntry> entries,
    required UserSessionState session,
  }) async {
    if (!canRemoveFor(session)) {
      return const MatrixBatchRemoveResult(
        removed: 0,
        failed: 0,
        emptiedActivityIds: [],
      );
    }
    final seenIds = <int>{};
    final touchedActivityIds = <int>{};
    var removed = 0, failed = 0;
    for (final entry in entries) {
      final id = entry.assignmentId;
      if (id == null || !seenIds.add(id)) continue;
      try {
        await repo.deleteAssignment(id, actor: session);
        touchedActivityIds.add(entry.activityId);
        removed++;
      } catch (_) {
        failed++;
      }
    }
    final emptied = <int>[];
    for (final aid in touchedActivityIds) {
      if (await repo.countAssignmentsForActivity(aid) == 0) emptied.add(aid);
    }
    return MatrixBatchRemoveResult(
      removed: removed,
      failed: failed,
      emptiedActivityIds: emptied,
    );
  }
}
