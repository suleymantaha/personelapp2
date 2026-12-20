import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapOperationCard extends StatelessWidget {
  const TemgundrapOperationCard({
    required this.index,
    required this.totalCount,
    required this.operation,
    required this.conflicts,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
    required this.onMoveUp,
    required this.onMoveDown,
    super.key,
  });

  final int index;
  final int totalCount;
  final TemgundrapOperation operation;
  final List<TemgundrapConflict> conflicts;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasConflict = conflicts.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    final windowText =
        '${TemgundrapFormatters.militaryDateTime(operation.startAt)} → ${TemgundrapFormatters.militaryDateTime(operation.endAt)}';

    return Card(
      key: Key('operation-card-$index'),
      shape: hasConflict
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.error, width: 1.2),
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        hasConflict ? scheme.errorContainer : null,
                    foregroundColor:
                        hasConflict ? scheme.onErrorContainer : null,
                    child: Text('${index + 1}'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          operation.operationArea,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${operation.commander.name} • ${l10n.bulkImportBlockPersonnelCount(operation.totalStrength)}\n${operation.purpose}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          windowText,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasConflict) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: conflicts
                      .map(
                        (c) => Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: scheme.onErrorContainer,
                          ),
                          backgroundColor: scheme.errorContainer,
                          label: Text(
                            c.kind == TemgundrapConflictKind.commander
                                ? l10n.temgundrapConflictCommanderLine(
                                    c.label,
                                    c.otherIndex + 1,
                                    _shortWindow(c.otherOperation),
                                  )
                                : l10n.temgundrapConflictVehicleLine(
                                    c.label,
                                    c.otherIndex + 1,
                                    _shortWindow(c.otherOperation),
                                  ),
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onErrorContainer,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: Key('move-up-operation-$index'),
                    tooltip: l10n.commonMoveUp,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: index > 0 ? onMoveUp : null,
                  ),
                  IconButton(
                    key: Key('move-down-operation-$index'),
                    tooltip: l10n.commonMoveDown,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.arrow_downward),
                    onPressed: index < totalCount - 1 ? onMoveDown : null,
                  ),
                  IconButton(
                    key: Key('duplicate-operation-$index'),
                    tooltip: l10n.temgundrapDuplicateOperationTooltip,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: onDuplicate,
                  ),
                  IconButton(
                    key: Key('edit-operation-$index'),
                    tooltip: l10n.temgundrapEditOperationTooltip,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    key: Key('delete-operation-$index'),
                    tooltip: l10n.temgundrapDeleteOperationTooltip,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _shortWindow(TemgundrapOperation op) {
    String fmt(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '${fmt(op.startAt)}-${fmt(op.endAt)}';
  }
}
