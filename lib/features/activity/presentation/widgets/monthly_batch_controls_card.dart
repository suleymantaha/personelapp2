import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<MonthlyBatchExportFormat>(
            showSelectedIcon: true,
            segments: [
              ButtonSegment(
                value: MonthlyBatchExportFormat.excelMultiSheet,
                label: Text(
                  l10n.monthlyBatchFormatSingleExcelShort,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: MonthlyBatchExportFormat.pdf,
                label: Text(
                  l10n.monthlyBatchFormatSeparatePdfShort,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: MonthlyBatchExportFormat.excel,
                label: Text(
                  l10n.monthlyBatchFormatSeparateExcelShort,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {format},
            onSelectionChanged:
                exporting ? null : (s) => onFormatChanged(s.first),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
          _ToggleOptionRow(
            title: l10n.monthlyBatchApplyXRuleLabel,
            subtitle: l10n.monthlyBatchApplyXRuleSub,
            value: applyXRule,
            enabled: !exporting,
            onChanged: onApplyXRuleChanged,
          ),
          if (!applyXRule) ...[
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
            _ToggleOptionRow(
              title: l10n.monthlyBatchRankOrderLabel,
              value: rankOrdered,
              enabled: !exporting,
              onChanged: onRankOrderChanged,
            ),
          ],
          if (progressText != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: const LinearProgressIndicator(minHeight: 5),
            ),
            const SizedBox(height: 6),
            Text(
              progressText!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _ToggleOptionRow extends StatelessWidget {
  const _ToggleOptionRow({
    required this.title,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: enabled ? () => onChanged(!value) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
            ),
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
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final date = DateTime.parse(plan.date);
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final dayNumber = DateFormat('dd', 'tr').format(date);
    final weekdayShort = DateFormat('EEE', 'tr').format(date).toUpperCase();
    final fullDateLabel = DateFormat('d MMMM EEEE', 'tr').format(date);

    final weekendColor =
        dark ? AppColors.pendingDark : AppColors.statusPendingTextLight;
    final badgeBg = isWeekend
        ? weekendColor.withValues(alpha: dark ? 0.16 : 0.12)
        : cs.surfaceContainerHigh;
    final badgeBorder = isWeekend
        ? weekendColor.withValues(alpha: dark ? 0.45 : 0.35)
        : cs.outlineVariant;
    final badgeFg = isWeekend ? weekendColor : cs.onSurface;
    final badgeSubFg = isWeekend
        ? weekendColor.withValues(alpha: 0.9)
        : cs.onSurfaceVariant;

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(
          color: plan.isCustomized
              ? cs.primary.withValues(alpha: 0.45)
              : cs.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: plan.hasAnyCards ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 48,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: badgeBorder),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayNumber,
                      style: TextStyle(
                        color: badgeFg,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weekdayShort,
                      style: TextStyle(
                        color: badgeSubFg,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            fullDateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (plan.isCustomized) ...[
                          const SizedBox(width: 8),
                          ArchiveMetricPill(
                            label: l10n.monthlyBatchDayCustomizedBadge,
                            color: cs.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (plan.hasAnyCards)
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          ArchiveMetricPill(
                            label: l10n.monthlyBatchTodayCountPill(
                              plan.selectedCurrentIds.length,
                            ),
                          ),
                          ArchiveMetricPill(
                            label: l10n.monthlyBatchCarryoverCountPill(
                              plan.selectedPreviousIds.length,
                            ),
                          ),
                          ArchiveMetricPill(
                            label: l10n.monthlyBatchPeopleCountPill(
                              plan.uniqueSelectedPeople.length,
                            ),
                            icon: Icons.groups_2_outlined,
                            color: cs.primary,
                          ),
                        ],
                      )
                    else
                      Text(
                        l10n.monthlyBatchDayNoCards,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (plan.hasAnyCards) ...[
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
