import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_timeline_card.dart';

class TemgundrapOperationsSection extends StatelessWidget {
  const TemgundrapOperationsSection({
    required this.operations,
    required this.onImportFromActivities,
    required this.onLoadLastDay,
    required this.onPickFromArchive,
    required this.onAddOperation,
    required this.onEditOperation,
    required this.onDeleteOperation,
    required this.onDuplicateOperation,
    required this.onMoveOperation,
    super.key,
  });

  final List<TemgundrapOperation> operations;
  final VoidCallback onImportFromActivities;
  final VoidCallback onLoadLastDay;
  final VoidCallback onPickFromArchive;
  final VoidCallback onAddOperation;
  final ValueChanged<int> onEditOperation;
  final ValueChanged<int> onDeleteOperation;
  final ValueChanged<int> onDuplicateOperation;
  final void Function(int index, int delta) onMoveOperation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final conflictMap = TemgundrapConflictChecker.checkAll(operations);
    final totalForce = operations.fold<int>(0, (sum, op) => sum + op.strength.total);
    final totalVehicles = operations.fold<int>(0, (sum, op) => sum + op.vehicles.length);
    final showTimeline = operations.length >= 2 || conflictMap.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.temgundrapOperations,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  if (operations.isNotEmpty)
                    Text(
                      l10n.temgundrapDocumentStatsLine(
                        operations.length,
                        totalForce,
                        totalVehicles,
                      ),
                      style: TextStyle(fontSize: 12, color: context.textSecondary),
                    ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('add-operation'),
              onPressed: onAddOperation,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.temgundrapAddOperation),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              OutlinedButton.icon(
                key: const Key('import-from-activities'),
                onPressed: onImportFromActivities,
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                icon: const Icon(Icons.playlist_add_rounded, size: 18),
                label: Text(l10n.temgundrapImportFromActivities),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                key: const Key('load-last-day'),
                onPressed: onLoadLastDay,
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                icon: const Icon(Icons.history_rounded, size: 18),
                label: Text(l10n.temgundrapLoadLastDay),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                key: const Key('pick-from-archive'),
                onPressed: onPickFromArchive,
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                icon: const Icon(Icons.folder_open_outlined, size: 18),
                label: Text(l10n.temgundrapPickFromArchive),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (operations.isEmpty)
          AppCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.temgundrapNoOperationsAddedYet,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textSecondary),
              ),
            ),
          )
        else ...[
          if (showTimeline)
            TemgundrapTimelineCard(
              operations: operations,
              conflictMap: conflictMap,
              onTapOperation: onEditOperation,
            ),
          if (conflictMap.isNotEmpty) ...[
            AppNoticeBanner(
              key: const Key('operations-conflict-banner'),
              isWarning: true,
              icon: Icons.warning_amber_rounded,
              message: l10n.temgundrapConflictBannerCount(conflictMap.length),
            ),
            const SizedBox(height: AppSpacing.cardGap),
          ],
          for (var i = 0; i < operations.length; i++)
            TemgundrapOperationCard(
              index: i,
              totalCount: operations.length,
              operation: operations[i],
              conflicts: conflictMap[i] ?? const [],
              onEdit: () => onEditOperation(i),
              onDelete: () => onDeleteOperation(i),
              onDuplicate: () => onDuplicateOperation(i),
              onMoveUp: () => onMoveOperation(i, -1),
              onMoveDown: () => onMoveOperation(i, 1),
            ),
        ],
      ],
    );
  }
}
