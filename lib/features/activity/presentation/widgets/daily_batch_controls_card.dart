import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';

enum DailyBatchScopeMode { singleDay, month, range }

class DailyBatchScopeHeader extends StatelessWidget {
  const DailyBatchScopeHeader({
    super.key,
    required this.mode,
    required this.periodLabel,
    required this.exporting,
    required this.onModeChanged,
    required this.onShiftPeriod,
    required this.onPickRange,
  });

  final DailyBatchScopeMode mode;
  final String periodLabel;
  final bool exporting;
  final ValueChanged<DailyBatchScopeMode> onModeChanged;
  final ValueChanged<int> onShiftPeriod;
  final VoidCallback onPickRange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<DailyBatchScopeMode>(
          key: const Key('daily-batch-scope-selector'),
          segments: [
            ButtonSegment(
              value: DailyBatchScopeMode.singleDay,
              label: Text(l10n.dailyBatchModeSingleDay),
            ),
            ButtonSegment(
              value: DailyBatchScopeMode.month,
              label: Text(l10n.dailyBatchModeMonth),
            ),
            ButtonSegment(
              value: DailyBatchScopeMode.range,
              label: Text(l10n.dailyBatchModeRange),
            ),
          ],
          selected: {mode},
          onSelectionChanged:
              exporting ? null : (selection) => onModeChanged(selection.first),
        ),
        const SizedBox(height: 8),
        if (mode == DailyBatchScopeMode.range)
          OutlinedButton.icon(
            key: const Key('daily-batch-range-picker'),
            onPressed: exporting ? null : onPickRange,
            icon: const Icon(Icons.date_range_outlined, size: 18),
            label: Text(periodLabel),
          )
        else
          Row(
            children: [
              IconButton(
                key: const Key('daily-batch-prev-period'),
                onPressed: exporting ? null : () => onShiftPeriod(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  periodLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                key: const Key('daily-batch-next-period'),
                onPressed: exporting ? null : () => onShiftPeriod(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}

class DailyBatchControlsCard extends StatelessWidget {
  const DailyBatchControlsCard({
    super.key,
    required this.activeGroups,
    required this.totalGroups,
    required this.isSingleDay,
    required this.format,
    required this.rankOrdered,
    required this.exporting,
    required this.onFormatChanged,
    required this.onRankOrderChanged,
  });

  final int activeGroups;
  final int totalGroups;
  final bool isSingleDay;
  final MonthlyBatchExportFormat format;
  final bool rankOrdered;
  final bool exporting;
  final ValueChanged<MonthlyBatchExportFormat> onFormatChanged;
  final ValueChanged<bool> onRankOrderChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  l10n.dailyBatchActiveGroupsSummary(activeGroups, totalGroups),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                SegmentedButton<MonthlyBatchExportFormat>(
                  segments: [
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.excelMultiSheet,
                      label: Text(
                        isSingleDay
                            ? l10n.dailyBatchFormatMultiSheet
                            : l10n.monthlyBatchFormatMultiSheetExcel,
                      ),
                    ),
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.pdf,
                      label: Text(l10n.dailyBatchFormatPdf),
                    ),
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.excel,
                      label: Text(l10n.dailyBatchFormatExcel),
                    ),
                  ],
                  selected: {format},
                  onSelectionChanged: exporting
                      ? null
                      : (selection) => onFormatChanged(selection.first),
                ),
              ],
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: rankOrdered,
              title: Text(l10n.monthlyBatchRankOrderLabel),
              onChanged: exporting ? null : onRankOrderChanged,
            ),
          ],
        ),
      ),
    );
  }
}
