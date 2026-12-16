import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';

class DailyBatchGroupTabs extends StatelessWidget {
  const DailyBatchGroupTabs({
    super.key,
    required this.rangePlans,
    required this.selectedIndex,
    required this.exporting,
    required this.onSelectGroup,
    required this.onToggleEnabled,
    required this.onAddGroup,
  });

  final List<ArchiveRangeGroupPlan> rangePlans;
  final int selectedIndex;
  final bool exporting;
  final ValueChanged<int> onSelectGroup;
  final void Function(int index, bool enabled) onToggleEnabled;
  final VoidCallback onAddGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < rangePlans.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _buildGroupTab(context, i, rangePlans[i], cs, l10n),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          ActionChip(
            key: const Key('daily-batch-add-group-chip'),
            avatar: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.dailyBatchAddGroupShort),
            onPressed: exporting ? null : onAddGroup,
          ),
        ],
      ),
    );
  }

  Widget _buildGroupTab(
    BuildContext context,
    int i,
    ArchiveRangeGroupPlan plan,
    ColorScheme cs,
    dynamic l10n,
  ) {
    final selected = i == selectedIndex;
    final countLabel = l10n.dailyBatchGroupDaysCount(
      plan.activeDayCount,
      plan.dayPlans.length,
    ) as String;
    return Material(
      color: selected ? cs.primaryContainer : cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        key: Key('daily-batch-group-tab-$i'),
        borderRadius: BorderRadius.circular(999),
        onTap: () => onSelectGroup(i),
        child: Padding(
          padding: const EdgeInsets.only(left: 4, right: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                key: Key('daily-batch-group-check-$i'),
                visualDensity: VisualDensity.compact,
                value: plan.group.enabled,
                onChanged:
                    exporting ? null : (v) => onToggleEnabled(i, v ?? true),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 115),
                child: Text(
                  plan.group.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            selected ? cs.onPrimaryContainer : cs.onSurface,
                      ),
                ),
              ),
              const SizedBox(width: 6),
              ArchiveMetricPill(
                label: countLabel,
                color: selected ? cs.primary : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DailyBatchSingleDayGroupCard extends StatelessWidget {
  const DailyBatchSingleDayGroupCard({
    super.key,
    required this.index,
    required this.groupPlan,
    required this.exporting,
    required this.onToggleEnabled,
    required this.onEditCards,
    required this.onApplySelection,
  });

  final int index;
  final ArchiveRangeGroupPlan groupPlan;
  final bool exporting;
  final ValueChanged<bool> onToggleEnabled;
  final VoidCallback onEditCards;
  final VoidCallback? onApplySelection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final dayPlan = groupPlan.dayPlans.single;
    final peopleCount = dayPlan.uniqueSelectedPeople.length;
    final sources = dayPlan.selectedSources;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: groupPlan.group.enabled
              ? cs.outlineVariant
              : cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Checkbox(
                      visualDensity: VisualDensity.compact,
                      value: groupPlan.group.enabled,
                      onChanged: exporting
                          ? null
                          : (v) => onToggleEnabled(v ?? true),
                    ),
                    Expanded(
                      child: Text(
                        groupPlan.group.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ArchiveMetricPill(
                      label: l10n.collapsibleSquadPersonCount(peopleCount),
                      color: cs.primary,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 2),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (dayPlan.hasSelection)
                        ArchiveMetricPill(
                          label: l10n.dailyBatchGroupStats(
                            dayPlan.selectedCurrentIds.length,
                            dayPlan.selectedPreviousIds.length,
                            peopleCount,
                          ),
                        )
                      else
                        ArchiveMetricPill(label: l10n.dailyBatchGroupEmpty),
                      for (final card in sources.take(2))
                        ArchiveMetricPill(label: card.faaliyetAdi),
                      if (sources.length > 2)
                        ArchiveMetricPill(label: '+${sources.length - 2}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    key: Key('daily-batch-single-edit-$index'),
                    onPressed: exporting ? null : onEditCards,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(l10n.archiveBatchSelectCardsAction),
                  ),
                ),
                if (onApplySelection != null) ...[
                  VerticalDivider(width: 1, color: cs.outlineVariant),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: exporting || !dayPlan.hasSelection
                          ? null
                          : onApplySelection,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.checklist_rtl_outlined, size: 16),
                      label: Text(l10n.archiveBatchApplyArchiveAction),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DailyBatchRangeDayTile extends StatelessWidget {
  const DailyBatchRangeDayTile({
    super.key,
    required this.plan,
    required this.onEdit,
  });

  final DailyBatchGroupPlan plan;
  final VoidCallback? onEdit;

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
    final hasAnyCards =
        plan.currentCards.isNotEmpty || plan.previousCards.isNotEmpty;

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
        onTap: hasAnyCards ? onEdit : null,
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
                    if (plan.hasSelection)
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          ArchiveMetricPill(
                            label: l10n.monthlyBatchTodayCountPill(
                              plan.selectedCurrentIds.length,
                            ),
                          ),
                          if (plan.selectedPreviousIds.isNotEmpty)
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
                        l10n.dailyBatchGroupEmpty,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (hasAnyCards) ...[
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
