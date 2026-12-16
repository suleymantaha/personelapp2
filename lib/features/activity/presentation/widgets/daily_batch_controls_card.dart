import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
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
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<DailyBatchScopeMode>(
          key: const Key('daily-batch-scope-selector'),
          showSelectedIcon: false,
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
        const SizedBox(height: 10),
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
              _PeriodArrowButton(
                key: const Key('daily-batch-prev-period'),
                icon: Icons.chevron_left_rounded,
                onPressed: exporting ? null : () => onShiftPeriod(-1),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        periodLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _PeriodArrowButton(
                key: const Key('daily-batch-next-period'),
                icon: Icons.chevron_right_rounded,
                onPressed: exporting ? null : () => onShiftPeriod(1),
              ),
            ],
          ),
      ],
    );
  }
}

class _PeriodArrowButton extends StatelessWidget {
  const _PeriodArrowButton({
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: cs.onSurfaceVariant, size: 22),
        ),
      ),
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<MonthlyBatchExportFormat>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: MonthlyBatchExportFormat.excelMultiSheet,
                label: Text(
                  isSingleDay
                      ? l10n.dailyBatchFormatMultiSheet
                      : l10n.monthlyBatchFormatMultiSheetExcel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: MonthlyBatchExportFormat.pdf,
                label: Text(
                  l10n.dailyBatchFormatPdf,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: MonthlyBatchExportFormat.excel,
                label: Text(
                  l10n.dailyBatchFormatExcel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {format},
            onSelectionChanged: exporting
                ? null
                : (selection) => onFormatChanged(selection.first),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.monthlyBatchRankOrderLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
              ArchiveMetricPill(
                label: l10n.archiveBatchActiveShort(activeGroups, totalGroups),
                color: cs.primary,
              ),
              const SizedBox(width: 6),
              Switch(
                value: rankOrdered,
                onChanged: exporting ? null : onRankOrderChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
