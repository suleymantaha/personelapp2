import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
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
    final areaSingleLine = operation.operationArea.replaceAll('\n', ' ').trim();
    final purposeSingleLine = operation.purpose.replaceAll('\n', ' ').trim();
    final windowText =
        '${TemgundrapFormatters.militaryDateTime(operation.startAt)} → ${TemgundrapFormatters.militaryDateTime(operation.endAt)}';

    return AppCard(
      key: Key('operation-card-$index'),
      borderColor: hasConflict ? scheme.error : null,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasConflict ? scheme.errorContainer : context.accentSubtleBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: hasConflict ? scheme.onErrorContainer : context.accentOrOlive,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      areaSingleLine,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${operation.commander.name} • ${l10n.bulkImportBlockPersonnelCount(operation.totalStrength)}'
                      '${operation.vehicles.isEmpty ? '' : ' • ${operation.vehicles.length} ${l10n.temgundrapSummaryVehicles.toLowerCase()}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$windowText • $purposeSingleLine',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasConflict) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final c in conflicts)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 14, color: scheme.onErrorContainer),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            c.kind == TemgundrapConflictKind.commander
                                ? l10n.temgundrapConflictCommanderLine(c.label, c.otherIndex + 1, _shortWindow(c.otherOperation))
                                : l10n.temgundrapConflictVehicleLine(c.label, c.otherIndex + 1, _shortWindow(c.otherOperation)),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Divider(height: 1, color: context.cardBorderColor.withValues(alpha: 0.6)),
          Row(
            children: [
              const Spacer(),
              IconButton(
                key: Key('move-up-operation-$index'),
                tooltip: l10n.commonMoveUp,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.arrow_upward_rounded),
                onPressed: index > 0 ? onMoveUp : null,
              ),
              IconButton(
                key: Key('move-down-operation-$index'),
                tooltip: l10n.commonMoveDown,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.arrow_downward_rounded),
                onPressed: index < totalCount - 1 ? onMoveDown : null,
              ),
              IconButton(
                key: Key('duplicate-operation-$index'),
                tooltip: l10n.temgundrapDuplicateOperationTooltip,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_outlined),
                onPressed: onDuplicate,
              ),
              IconButton(
                key: Key('edit-operation-$index'),
                tooltip: l10n.temgundrapEditOperationTooltip,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
              IconButton(
                key: Key('delete-operation-$index'),
                tooltip: l10n.temgundrapDeleteOperationTooltip,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                color: scheme.error,
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _shortWindow(TemgundrapOperation op) {
    String fmt(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '${fmt(op.startAt)}-${fmt(op.endAt)}';
  }
}
