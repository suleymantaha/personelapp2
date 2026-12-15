import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

enum MatrixBatchActionMode { add, remove }

class MatrixBatchToolbar extends StatelessWidget {
  const MatrixBatchToolbar({
    super.key,
    required this.mode,
    required this.canRemove,
    required this.duties,
    required this.selectedDuty,
    required this.selectedCardName,
    required this.selectedCount,
    required this.busy,
    required this.onModeChanged,
    required this.onDutyChanged,
    required this.onCardNameChanged,
    required this.onApply,
    required this.onCancel,
  });

  static List<String> quickCardNamesFor(AppLocalizations l10n) => [
        l10n.matrixQuickCardHeybet,
        l10n.matrixQuickCardReadyForce,
        l10n.matrixQuickCardGuluskur,
        l10n.matrixQuickCardWatch,
        l10n.matrixQuickCardLeaveReport,
      ];

  final MatrixBatchActionMode mode;
  final bool canRemove;
  final List<String> duties;
  final String? selectedDuty;
  final String? selectedCardName;
  final int selectedCount;
  final bool busy;
  final ValueChanged<MatrixBatchActionMode> onModeChanged;
  final ValueChanged<String> onDutyChanged;
  final ValueChanged<String> onCardNameChanged;
  final VoidCallback onApply;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final isRemove = mode == MatrixBatchActionMode.remove;
    final quickCards = quickCardNamesFor(l10n);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isRemove
            ? cs.errorContainer.withValues(alpha: 0.35)
            : cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRemove ? cs.error.withValues(alpha: 0.5) : cs.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canRemove) ...[
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<MatrixBatchActionMode>(
                segments: [
                  ButtonSegment(
                    value: MatrixBatchActionMode.add,
                    icon: const Icon(Icons.add_circle_outline, size: 16),
                    label: Text(l10n.matrixBatchAddSegment),
                  ),
                  ButtonSegment(
                    value: MatrixBatchActionMode.remove,
                    icon: const Icon(Icons.remove_circle_outline, size: 16),
                    label: Text(l10n.matrixBatchRemoveSegment),
                  ),
                ],
                selected: {mode},
                onSelectionChanged:
                    busy ? null : (s) => onModeChanged(s.first),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (!isRemove) ...[
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedDuty,
                    isExpanded: true,
                    hint: Text(
                      l10n.matrixBatchSelectDutyHint,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isDense: true,
                    decoration: InputDecoration(
                      labelText: l10n.matrixBatchDutyLabel,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    items: duties
                        .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: busy
                        ? null
                        : (v) {
                            if (v != null) onDutyChanged(v);
                          },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedCardName,
                    isExpanded: true,
                    hint: Text(
                      l10n.matrixBatchSelectCardHint,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isDense: true,
                    decoration: InputDecoration(
                      labelText: l10n.matrixBatchFallbackCardLabel,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    items: quickCards
                        .map((n) => DropdownMenuItem(
                              value: n,
                              child: Text(n, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: busy
                        ? null
                        : (v) {
                            if (v != null) onCardNameChanged(v);
                          },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.matrixBatchTapDaysToAdd,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else
            Text(
              l10n.matrixBatchTapDaysToRemove,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.error,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: busy ? null : onCancel,
                child: Text(l10n.commonClose),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: isRemove
                    ? FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      )
                    : null,
                onPressed: (busy ||
                        selectedCount == 0 ||
                        (!isRemove &&
                            (selectedDuty == null || selectedCardName == null)))
                    ? null
                    : onApply,
                icon: Icon(
                  isRemove ? Icons.delete_sweep_outlined : Icons.check,
                  size: 16,
                ),
                label: Text(
                  isRemove
                      ? l10n.matrixBatchRemoveCountButton(selectedCount)
                      : l10n.matrixBatchAddCountButton(selectedCount),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
