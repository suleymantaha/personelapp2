import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/presentation/activity_detail_screen.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import_dialog.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/task_team_confirmation.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_summary_card.dart';
import 'package:personelapp2/features/activity/services/roster_image_import_service.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';
import 'package:personelapp2/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/backup_restore_dialog.dart';

class DashboardActions {
  const DashboardActions._();

  static Future<void> openTextImport(
    BuildContext context,
    WidgetRef ref, {
    String? initialText,
  }) async {
    final db = ref.read(databaseProvider);
    final activityRepo = ref.read(activityRepositoryProvider);
    await showDialog<bool>(
      context: context,
      builder: (ctx) => BulkImportDialog(
        database: db,
        activityRepository: activityRepo,
        initialText: initialText,
      ),
    );
    if (!context.mounted) return;
    ref.invalidate(activityRepositoryProvider);
    ref.read(dashboardRefreshTickProvider.notifier).state++;
  }

  static Future<void> openImageImport(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final service = RosterImageImportService();
    if (!service.isSupportedPlatform) {
      AppNotifications.warning(l10n.dashboardOcrPlatformWarning);
      return;
    }
    try {
      final result = await service.pickAndExtract();
      if (result == null || !context.mounted) return;
      final db = ref.read(databaseProvider);
      final activityRepo = ref.read(activityRepositoryProvider);
      await showDialog<bool>(
        context: context,
        builder: (ctx) => BulkImportDialog(
          database: db,
          activityRepository: activityRepo,
          initialText: result.bulkImportText,
          isImageImport: true,
        ),
      );
      if (!context.mounted) return;
      ref.invalidate(activityRepositoryProvider);
      ref.read(dashboardRefreshTickProvider.notifier).state++;
    } on RosterImageImportUnsupportedException catch (e) {
      AppNotifications.warning(e.toString());
    } on RosterImageImportNoNamesException catch (e) {
      AppNotifications.warning(e.toString());
    } on Object catch (e) {
      AppNotifications.error(l10n.dashboardImageReadError(e.toString()));
    }
  }

  static Future<void> openBackup(BuildContext context, WidgetRef ref) async {
    final restored = await showBackupRestoreSurface(
      context: context,
      database: ref.read(databaseProvider),
    );
    if (!context.mounted) return;
    if (restored) {
      ref.invalidate(allPersonnelProvider);
      ref.invalidate(allSquadsProvider);
      ref.invalidate(allCommandersProvider);
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
    }
    ref.read(dashboardRefreshTickProvider.notifier).state++;
  }

  static Future<void> handleDayCardTap(
    BuildContext context,
    WidgetRef ref, {
    required DashboardDayPlan plan,
    required DashboardDayCardItem item,
    required bool isAdmin,
  }) async {
    if (!item.isMissing && item.activityId != null) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(
            activityId: item.activityId!,
            actionsBuilder: isAdmin
                ? (ctx, detailRef, current, assignments) => ActivityCard(
                      activity: current,
                      onDateChanged: (_) => detailRef
                          .read(dashboardRefreshTickProvider.notifier)
                          .state++,
                    ).buildAdminActions(
                      ctx,
                      detailRef,
                      hasPending: assignments
                          .any((a) => a.durum == AssignmentStatus.beklemede),
                    )
                : (_, __, ___, ____) => const SizedBox.shrink(),
          ),
        ),
      );
      if (context.mounted) {
        ref.read(dashboardRefreshTickProvider.notifier).state++;
      }
      return;
    }

    if (item.copySourceActivityId == null || !isAdmin) {
      await AppNavigator.toActivityForm(
        context,
        initialDate: plan.date,
        initialTemplate: item.title,
      );
      return;
    }

    final l10n = context.l10n;
    final dateText = DateFormat('d MMMM', 'tr_TR').format(plan.date);
    final choice = await showModernActionSheet<String>(
      context,
      title: l10n.dashboardTomorrowCardSheetTitle(item.title, dateText),
      subtitle: l10n.dashboardTomorrowCardSheetSubtitle,
      icon: Icons.event_available_outlined,
      options: [
        ModernActionOption(
          value: 'create',
          title: l10n.dashboardCreateNewForTomorrowAction,
          subtitle: l10n.dashboardCreateNewForTomorrowSubtitle,
          icon: Icons.edit_calendar_outlined,
        ),
        ModernActionOption(
          value: 'copy',
          title: l10n.dashboardCopyFromTodayAction,
          subtitle: l10n.dashboardCopyFromTodaySubtitle,
          icon: Icons.copy_all_outlined,
        ),
      ],
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'create') {
      await AppNavigator.toActivityForm(
        context,
        initialDate: plan.date,
        initialTemplate: item.title,
      );
      return;
    }
    await _copySourceCardToTargetDate(
      context,
      ref,
      sourceActivityId: item.copySourceActivityId!,
      targetDateIso: plan.dateIso,
    );
  }

  static Future<void> _copySourceCardToTargetDate(
    BuildContext context,
    WidgetRef ref, {
    required int sourceActivityId,
    required String targetDateIso,
  }) async {
    final actor = ref.read(userSessionProvider);
    if (actor == null || !actor.isAdmin) return;
    final l10n = context.l10n;
    final repository = ref.read(activityRepositoryProvider);
    try {
      final db = repository.db;
      final source = await (db.select(db.gunlukFaaliyetTable)
            ..where((a) => a.id.equals(sourceActivityId)))
          .getSingleOrNull();
      if (source == null || !context.mounted) return;
      final assignments = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((a) => a.faaliyetId.equals(sourceActivityId)))
          .get();
      if (!context.mounted) return;
      if (assignments.isEmpty) {
        AppNotifications.info(l10n.activityCopyEmptyNotice);
        return;
      }
      final choices = await confirmTaskTeams(
        context: context,
        repository: repository,
        date: targetDateIso,
        assignments: [
          for (final row in assignments)
            PersonnelAssignmentInput(
              personnelId: row.personelId,
              duty: row.gorevVeyaIzin,
              note: row.aciklama,
            ),
        ],
        actor: actor,
      );
      if (choices == null || !context.mounted) return;
      final result = await repository.copyActivityToDate(
        activityId: sourceActivityId,
        newDate: targetDateIso,
        actor: actor,
        expectedDate: source.tarih,
        expectedAssignments: assignments,
        teamConfirmations: choices,
      );
      if (!context.mounted) return;
      ref.read(dashboardRefreshTickProvider.notifier).state++;
      final summary = l10n.activityCopyResultSummary(
        result.addedCount,
        result.alreadyAssignedCount,
        result.conflictSkippedCount,
      );
      if (result.conflictSkippedCount > 0) {
        AppNotifications.warning(
          [summary, ...result.conflictDescriptions].join('\n'),
        );
      } else if (result.addedCount > 0) {
        AppNotifications.success(summary);
      } else {
        AppNotifications.info(summary);
      }
    } on AssignmentConflictException catch (error) {
      if (context.mounted) {
        AppNotifications.error(error.localizedMessage(l10n));
      }
    } on Object {
      if (context.mounted) {
        AppNotifications.error(l10n.activityCopyFailedError);
      }
    }
  }
}
