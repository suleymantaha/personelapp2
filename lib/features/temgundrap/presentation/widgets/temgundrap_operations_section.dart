import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final totalForce = operations.fold<int>(0, (sum, op) => sum + op.strength.total);
    final totalVehicles = operations.fold<int>(0, (sum, op) => sum + op.vehicles.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.temgundrapOperations,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (operations.isNotEmpty)
              Chip(
                label: Text(
                  l10n.temgundrapDocumentStatsLine(
                    operations.length,
                    totalForce,
                    totalVehicles,
                  ),
                ),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('import-from-activities'),
              onPressed: onImportFromActivities,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text(l10n.temgundrapImportFromActivities),
            ),
            OutlinedButton.icon(
              key: const Key('load-last-day'),
              onPressed: onLoadLastDay,
              icon: const Icon(Icons.history_rounded),
              label: Text(l10n.temgundrapLoadLastDay),
            ),
            OutlinedButton.icon(
              key: const Key('pick-from-archive'),
              onPressed: onPickFromArchive,
              icon: const Icon(Icons.folder_open_outlined),
              label: Text(l10n.temgundrapPickFromArchive),
            ),
            FilledButton.icon(
              key: const Key('add-operation'),
              onPressed: onAddOperation,
              icon: const Icon(Icons.add),
              label: Text(l10n.temgundrapAddOperation),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (operations.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(l10n.temgundrapNoOperationsAddedYet),
            ),
          )
        else ...[
          TemgundrapTimelineCard(
            operations: operations,
            conflictMap: conflictMap,
            onTapOperation: onEditOperation,
          ),
          if (conflictMap.isNotEmpty)
            Card(
              key: const Key('operations-conflict-banner'),
              color: scheme.errorContainer,
              child: ListTile(
                dense: true,
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color: scheme.onErrorContainer,
                ),
                title: Text(
                  l10n.temgundrapConflictBannerCount(conflictMap.length),
                  style: TextStyle(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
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
