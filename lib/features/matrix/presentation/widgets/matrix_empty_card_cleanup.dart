import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';

/// Prompts the admin to delete daily activity cards that became empty after
/// a move or removal operation.
Future<void> promptAndDeleteEmptyActivities(
  BuildContext context, {
  required ActivityRepository repo,
  required UserSessionState session,
  required List<({int activityId, String activityName})> emptied,
}) async {
  if (!session.isAdmin || emptied.isEmpty) return;
  final seen = <int>{};
  for (final item in emptied) {
    if (!seen.add(item.activityId) || !context.mounted) continue;
    final l10n = context.l10n;
    final deleteEmpty = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.matrixManageCleanEmptyCardTitle),
        content: Text(
          l10n.matrixManageCleanEmptyCardConfirm(item.activityName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.matrixManageKeepCard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.matrixManageDeleteCard),
          ),
        ],
      ),
    );
    if (deleteEmpty == true) {
      await repo.deleteActivity(activityId: item.activityId, actor: session);
    }
  }
}
