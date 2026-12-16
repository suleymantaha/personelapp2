import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';

class MonthlyBatchControlsCard extends StatelessWidget {
  const MonthlyBatchControlsCard({
    super.key,
    required this.readyDays,
    required this.totalDays,
    required this.format,
    required this.applyXRule,
    required this.rankOrdered,
    required this.exporting,
    required this.onFormatChanged,
    required this.onApplyXRuleChanged,
    required this.onRankOrderChanged,
    this.progressText,
  });

  final int readyDays;
  final int totalDays;
  final MonthlyBatchExportFormat format;
  final bool applyXRule;
  final bool rankOrdered;
  final bool exporting;
  final ValueChanged<MonthlyBatchExportFormat> onFormatChanged;
  final ValueChanged<bool> onApplyXRuleChanged;
  final ValueChanged<bool> onRankOrderChanged;
  final String? progressText;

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
                  l10n.monthlyBatchSummaryDays(readyDays, totalDays),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                SegmentedButton<MonthlyBatchExportFormat>(
                  segments: [
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.excelMultiSheet,
                      label: Text(l10n.monthlyBatchFormatMultiSheetExcel),
                    ),
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.pdf,
                      label: Text(l10n.monthlyBatchFormatPdf),
                    ),
                    ButtonSegment(
                      value: MonthlyBatchExportFormat.excel,
                      label: Text(l10n.monthlyBatchFormatExcel),
                    ),
                  ],
                  selected: {format},
                  onSelectionChanged:
                      exporting ? null : (s) => onFormatChanged(s.first),
                ),
              ],
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: applyXRule,
              title: Text(l10n.monthlyBatchApplyXRuleLabel),
              subtitle: Text(l10n.monthlyBatchApplyXRuleSub),
              onChanged: exporting ? null : onApplyXRuleChanged,
            ),
            if (!applyXRule)
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: rankOrdered,
                title: Text(l10n.monthlyBatchRankOrderLabel),
                onChanged: exporting ? null : onRankOrderChanged,
              ),
            if (progressText != null) ...[
              const SizedBox(height: 6),
              const LinearProgressIndicator(),
              const SizedBox(height: 4),
              Text(
                progressText!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MonthlyBatchDayTile extends StatelessWidget {
  const MonthlyBatchDayTile({
    super.key,
    required this.plan,
    this.onTap,
  });

  final MonthlyBatchDayPlan plan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dayLabel =
        DateFormat('d MMM E', 'tr').format(DateTime.parse(plan.date));
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        dense: true,
        onTap: plan.hasAnyCards ? onTap : null,
        title: Row(
          children: [
            Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (plan.isCustomized) ...[
              const SizedBox(width: 8),
              Text(
                l10n.monthlyBatchDayCustomizedBadge,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ],
        ),
        subtitle: Text(
          plan.hasAnyCards
              ? l10n.monthlyBatchDayRowStats(
                  plan.selectedCurrentIds.length,
                  plan.selectedPreviousIds.length,
                  plan.uniqueSelectedPeople.length,
                )
              : l10n.monthlyBatchDayNoCards,
        ),
        trailing:
            plan.hasAnyCards ? const Icon(Icons.edit_outlined, size: 18) : null,
      ),
    );
  }
}
