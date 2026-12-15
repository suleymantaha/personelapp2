import 'package:material_ui/material_ui.dart';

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

  static const quickCardNames = [
    'HEYBET',
    'HAZIR KITA',
    'GÜLÜŞKÜR',
    'NÖBET',
    'İZİN / RAPOR',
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
    final cs = Theme.of(context).colorScheme;
    final isRemove = mode == MatrixBatchActionMode.remove;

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
                segments: const [
                  ButtonSegment(
                    value: MatrixBatchActionMode.add,
                    icon: Icon(Icons.add_circle_outline, size: 16),
                    label: Text('Seri Ekle'),
                  ),
                  ButtonSegment(
                    value: MatrixBatchActionMode.remove,
                    icon: Icon(Icons.remove_circle_outline, size: 16),
                    label: Text('Seri Çıkar'),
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
                    hint: const Text('Görev seç', overflow: TextOverflow.ellipsis),
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Görev',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                    hint: const Text('Kart seç', overflow: TextOverflow.ellipsis),
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Kart (yoksa)',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: quickCardNames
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
              'Eklemek istediğiniz günlere dokunun (günde tek kart varsa ona eklenir).',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else
            Text(
              'Çıkarmak istediğiniz dolu günlere dokunun.',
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
                child: const Text('Kapat'),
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
                      ? 'Çıkar ($selectedCount)'
                      : 'Ekle ($selectedCount)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
