import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_archive_picker_dialog.dart';

class TemgundrapFormWorkflowActions {
  const TemgundrapFormWorkflowActions._();

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  static String _shortWindow(TemgundrapOperation op) {
    String fmt(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '${fmt(op.startAt)}-${fmt(op.endAt)}';
  }

  /// Loads the latest saved document (excluding [currentDocumentId] if set),
  /// asks confirmation if [hasExistingOperations], and shifts operations to [targetDate].
  static Future<List<TemgundrapOperation>?> loadLastDayOperations({
    required BuildContext context,
    required TemgundrapRepository repository,
    required DateTime targetDate,
    required bool hasExistingOperations,
    String? currentDocumentId,
  }) async {
    final l10n = context.l10n;
    final List<TemgundrapDocument> all;
    try {
      all = await repository.getAll();
    } catch (error) {
      if (context.mounted) {
        AppNotifications.error(l10n.temgundrapFailedToLoad('$error'));
      }
      return null;
    }
    final source = all
        .where(
          (doc) => doc.id != currentDocumentId && doc.operations.isNotEmpty,
        )
        .firstOrNull;
    if (source == null) {
      AppNotifications.info(l10n.temgundrapLoadLastDayEmpty);
      return null;
    }

    if (hasExistingOperations && context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.temgundrapLoadLastDayConfirmTitle),
          content: Text(
            l10n.temgundrapLoadLastDayConfirmBody(
              _formatDate(source.date),
              source.operations.length,
              _formatDate(targetDate),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.temgundrapDescriptionTemplatesCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.temgundrapLoadAllConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return null;
    }

    final shifted = TemgundrapScheduleShifter.shiftAllToDate(
      source.operations,
      targetDate,
    );
    AppNotifications.success(
      l10n.temgundrapLoadLastDaySuccess(shifted.length, _formatDate(targetDate)),
    );
    return shifted;
  }

  /// Opens the archive picker dialog over previously saved documents.
  static Future<TemgundrapArchivePickResult?> pickFromArchive({
    required BuildContext context,
    required TemgundrapRepository repository,
    required DateTime targetDate,
    String? currentDocumentId,
  }) async {
    final l10n = context.l10n;
    final List<TemgundrapDocument> all;
    try {
      all = await repository.getAll();
    } catch (error) {
      if (context.mounted) {
        AppNotifications.error(l10n.temgundrapFailedToLoad('$error'));
      }
      return null;
    }
    final candidates =
        all.where((doc) => doc.id != currentDocumentId).toList();
    if (!context.mounted) return null;
    return showDialog<TemgundrapArchivePickResult>(
      context: context,
      builder: (_) => TemgundrapArchivePickerDialog(
        documents: candidates,
        targetDate: targetDate,
      ),
    );
  }

  /// Prompts user to confirm saving an operation with commander/vehicle overlaps.
  static Future<bool> confirmConflicts({
    required BuildContext context,
    required List<TemgundrapConflict> conflicts,
  }) async {
    if (conflicts.isEmpty) return true;
    final l10n = context.l10n;
    final lines = conflicts.map((c) {
      final window = _shortWindow(c.otherOperation);
      return c.kind == TemgundrapConflictKind.commander
          ? '• ${l10n.temgundrapConflictCommanderLine(c.label, c.otherIndex + 1, window)}'
          : '• ${l10n.temgundrapConflictVehicleLine(c.label, c.otherIndex + 1, window)}';
    }).join('\n');

    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(l10n.temgundrapConflictTitle),
        content: Text(lines),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.temgundrapDescriptionTemplatesCancel),
          ),
          FilledButton(
            key: const Key('conflict-save-anyway'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.temgundrapConflictSaveAnyway),
          ),
        ],
      ),
    );
    return proceed == true;
  }

  /// Opens a picker listing saved description templates from [repository].
  static Future<String?> pickDescriptionTemplate({
    required BuildContext context,
    required TemgundrapRepository repository,
  }) async {
    final l10n = context.l10n;
    final Map<String, List<String>> map;
    try {
      map = await repository.getDescriptionTemplates();
    } catch (error) {
      if (context.mounted) {
        AppNotifications.error(
          l10n.temgundrapDescriptionTemplatesOpenSaveFailed,
        );
      }
      return null;
    }
    final seen = <String>{};
    final items = <(String label, String text)>[
      for (final entry in map.entries)
        for (final text in entry.value)
          if (text.trim().isNotEmpty && seen.add(text.trim()))
            (entry.key, text.trim()),
      for (final preset in defaultTemgundrapDescriptionTemplates)
        if (seen.add(preset.text.trim())) (preset.label, preset.text.trim()),
    ];
    if (!context.mounted) return null;
    if (items.isEmpty) {
      AppNotifications.info(l10n.temgundrapNoDescriptionTemplates);
      return null;
    }
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.temgundrapUseDescriptionTemplate),
        content: SizedBox(
          width: 480,
          height: 320,
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, idx) {
              final item = items[idx];
              return ListTile(
                title: Text(item.$1),
                subtitle: Text(
                  item.$2,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => Navigator.pop(dialogContext, item.$2),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.temgundrapDescriptionTemplatesCancel),
          ),
        ],
      ),
    );
  }
}
