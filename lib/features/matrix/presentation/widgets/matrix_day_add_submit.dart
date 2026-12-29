import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/task_team_confirmation.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_form/existing_activity_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_empty_card_cleanup.dart';

/// Executes the add or move-to-new-card submission flow for [MatrixDayAddDialog].
/// Returns `true` when the record was persisted and the dialog should close.
Future<bool> submitMatrixDayAdd({
  required BuildContext context,
  required WidgetRef ref,
  required PersonelTableData person,
  required String dateStr,
  required UserSessionState session,
  required bool useExistingCard,
  required int? selectedActivityId,
  required String cardName,
  required String duty,
  required String? note,
  int? moveFromAssignmentId,
  String? sourceActivityName,
}) async {
  final l10n = context.l10n;
  final repo = ref.read(activityRepositoryProvider);
  final initialPayload = [
    PersonnelAssignmentInput(
      personnelId: person.id,
      duty: duty,
      note: note,
    ),
  ];

  try {
    final confirmed = await confirmTaskTeams(
      context: context,
      repository: repo,
      date: dateStr,
      assignments: initialPayload,
      actor: session,
    );
    if (confirmed == null || confirmed.isEmpty || !context.mounted) {
      return false;
    }
    final item = confirmed.first;
    int? emptiedSourceActivityId;

    if (moveFromAssignmentId != null) {
      final res = await repo.assignOrMoveOnMatrixDate(
        personelId: item.personnelId,
        targetDate: dateStr,
        duty: item.duty,
        actor: session,
        existingActivityId: useExistingCard ? selectedActivityId : null,
        newActivityName: useExistingCard ? null : cardName,
        note: item.note,
        taskTeamId: item.teamId,
        isOutsideTeam: item.isOutsideTeam,
        moveFromAssignmentId: moveFromAssignmentId,
      );
      emptiedSourceActivityId = res.emptiedSourceActivityId;
    } else if (useExistingCard) {
      await repo.addSingleAssignment(
        faaliyetId: selectedActivityId!,
        personelId: item.personnelId,
        gorevVeyaIzin: item.duty,
        tarih: dateStr,
        taskTeamId: item.teamId,
        isOutsideTeam: item.isOutsideTeam,
        aciklama: item.note,
        actor: session,
      );
    } else {
      final matches = await repo.findMatchingActivities(
        faaliyetAdi: cardName,
        tarih: dateStr,
        personnelAssignments: confirmed,
      );
      if (!context.mounted) return false;
      var shouldCreate = true;
      if (matches.isNotEmpty) {
        final choice = await ExistingActivityDialog.show(context, matches);
        if (choice == null || !context.mounted) return false;
        if (choice.action == ExistingActivityAction.merge) {
          shouldCreate = false;
          final mergeRes = await repo.mergeAssignmentsIntoActivity(
            expectedDate: dateStr,
            activityId: choice.activityId!,
            personnelAssignments: confirmed,
            updateDifferentAssignments: choice.updateDifferentAssignments,
            actor: session,
          );
          if (mergeRes.addedCount == 0 &&
              mergeRes.updatedCount == 0 &&
              mergeRes.conflictSkippedCount > 0) {
            throw AssignmentConflictException(
              l10n.assignmentConflictHasDutyOrRecord(dateStr),
              code: 'has_duty_or_record',
              date: dateStr,
              personnelId: item.personnelId,
            );
          }
        }
      }
      if (shouldCreate) {
        await repo.assignOrMoveOnMatrixDate(
          personelId: item.personnelId,
          targetDate: dateStr,
          duty: item.duty,
          actor: session,
          newActivityName: cardName,
          note: item.note,
          taskTeamId: item.teamId,
          isOutsideTeam: item.isOutsideTeam,
        );
      }
    }

    if (emptiedSourceActivityId != null && context.mounted) {
      await promptAndDeleteEmptyActivities(
        context,
        repo: repo,
        session: session,
        emptied: [
          (
            activityId: emptiedSourceActivityId,
            activityName: sourceActivityName ?? cardName,
          ),
        ],
      );
    }

    if (!context.mounted) return false;
    ref.invalidate(filteredActivitiesProvider);
    ref.invalidate(pendingAssignmentsProvider);
    final isCommander = !session.isAdmin;
    AppNotifications.approvalResult(
      isCommander
          ? l10n.matrixDayRecordSentForApproval
          : l10n.matrixDayRecordAddedForPerson(person.adSoyad),
      pendingApproval: isCommander,
    );
    return true;
  } on AssignmentConflictException {
    if (context.mounted) {
      AppNotifications.warning(
        l10n.matrixDayConflictWarning(person.adSoyad, dateStr),
      );
    }
    return false;
  } catch (e) {
    if (context.mounted) {
      AppNotifications.error(l10n.matrixDayAddFailed(e.toString()));
    }
    return false;
  }
}
