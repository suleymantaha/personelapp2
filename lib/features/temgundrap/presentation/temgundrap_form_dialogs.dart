import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_catalog_manager_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_description_templates_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_import_activities_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_editor_dialog.dart';

class TemgundrapFormDialogs {
  const TemgundrapFormDialogs._();

  static String snapshotJson({
    required DateTime date,
    required String unitTitle,
    required String approverName,
    required String approverRank,
    required String approverDuty,
    required bool isDraft,
    required List<TemgundrapOperation> operations,
  }) =>
      jsonEncode({
        'date': date.toIso8601String(),
        'unit': unitTitle,
        'name': approverName,
        'rank': approverRank,
        'duty': approverDuty,
        'draft': isDraft,
        'operations': operations.map((op) => op.toJson()).toList(),
      });

  static Future<TemgundrapOperation?> openOperationEditor(
    BuildContext context, {
    required List<TemgundrapOperation> existingOperations,
    required DateTime baseDate,
    TemgundrapOperation? initialOperation,
    int? excludeOperationIndex,
  }) =>
      showDialog<TemgundrapOperation>(
        context: context,
        barrierDismissible: false,
        builder: (_) => TemgundrapOperationEditorDialog(
          initialOperation: initialOperation,
          existingOperations: existingOperations,
          excludeOperationIndex: excludeOperationIndex,
          baseDate: baseDate,
        ),
      );

  static Future<List<TemgundrapOperation>> importFromActivities(
    BuildContext context, {
    required DateTime initialDate,
    required List<TemgundrapOperation> existingOperations,
  }) async {
    final imported = await showDialog<List<TemgundrapOperation>>(
      context: context,
      barrierDismissible: true,
      builder: (_) => TemgundrapImportActivitiesDialog(
        initialDate: initialDate,
        existingOperations: existingOperations,
      ),
    );
    if (imported == null || imported.isEmpty || !context.mounted) return const [];
    final existingIds = existingOperations.map((op) => op.id).toSet();
    final toAdd = imported.where((op) => existingIds.add(op.id)).toList();
    if (toAdd.isEmpty) {
      AppNotifications.info(context.l10n.temgundrapAllSelectedAlreadyAdded);
      return const [];
    }
    AppNotifications.success(context.l10n.temgundrapImportSuccess(toAdd.length));
    return toAdd;
  }

  static Future<void> openCatalogManager(BuildContext context) async {
    final updated = await showTemgundrapCatalogManager(context);
    if (updated != null && context.mounted) {
      AppNotifications.success(context.l10n.temgundrapCatalogSaved);
    }
  }

  static Future<void> openDescriptionTemplates(BuildContext context) async {
    try {
      await showTemgundrapDescriptionTemplates(context);
    } catch (error) {
      debugPrint('Temgundrap description templates failed: ${error.runtimeType}');
      if (context.mounted) {
        AppNotifications.error(
          context.l10n.temgundrapDescriptionTemplatesOpenSaveFailed,
        );
      }
    }
  }

  static Future<DateTime?> pickDocumentDate(
    BuildContext context,
    DateTime current,
  ) =>
      showDatePicker(
        context: context,
        initialDate: current,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );

  static Future<TemgundrapApproverDefaults?> loadApproverDefaults(
    BuildContext context,
    TemgundrapRepository repository,
  ) async {
    try {
      return await repository.getApproverDefaults();
    } catch (error) {
      if (context.mounted) {
        AppNotifications.error(
          context.l10n.temgundrapApproverDefaultsLoadFailed('$error'),
        );
      }
      return null;
    }
  }

  static Future<bool> saveDocument(
    BuildContext context, {
    required TemgundrapRepository repository,
    required TemgundrapDocument document,
  }) async {
    try {
      await repository.save(document);
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.temgundrapSaveFailed('$error'))),
        );
      }
      return false;
    }
  }
}
