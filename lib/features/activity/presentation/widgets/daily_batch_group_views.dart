import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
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
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: rangePlans.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final plan = rangePlans[i];
                final selected = i == selectedIndex;
                final countLabel = l10n.dailyBatchGroupDaysCount(
                  plan.activeDayCount,
                  plan.dayPlans.length,
                );
                return Material(
                  color: selected
                      ? cs.primaryContainer
                      : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: selected ? cs.primary : cs.outlineVariant,
                    ),
                  ),
                  child: InkWell(
                    key: Key('daily-batch-group-tab-$i'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelectGroup(i),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            key: Key('daily-batch-group-check-$i'),
                            visualDensity: VisualDensity.compact,
                            value: plan.group.enabled,
                            onChanged: exporting
                                ? null
                                : (v) => onToggleEnabled(i, v ?? true),
                          ),
                          Text(
                            '${plan.group.name} ($countLabel)',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? cs.onPrimaryContainer
                                      : cs.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            key: const Key('daily-batch-add-group-chip'),
            tooltip: l10n.dailyBatchAddGroup,
            onPressed: exporting ? null : onAddGroup,
            icon: const Icon(Icons.add, size: 20),
          ),
        ],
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
    final dayPlan = groupPlan.dayPlans.single;
    final cardNames =
        dayPlan.selectedSources.map((c) => c.faaliyetAdi).join(', ');
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: groupPlan.group.enabled,
          onChanged: exporting ? null : (v) => onToggleEnabled(v ?? true),
        ),
        title: Text(
          groupPlan.group.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dayPlan.hasSelection
                  ? l10n.dailyBatchGroupStats(
                      dayPlan.selectedCurrentIds.length,
                      dayPlan.selectedPreviousIds.length,
                      dayPlan.uniqueSelectedPeople.length,
                    )
                  : l10n.dailyBatchGroupEmpty,
            ),
            if (cardNames.isNotEmpty)
              Text(
                cardNames,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: Key('daily-batch-single-edit-$index'),
              tooltip: l10n.dailyBatchEditCardsTooltip,
              onPressed: exporting ? null : onEditCards,
              icon: const Icon(Icons.edit_outlined, size: 18),
            ),
            if (onApplySelection != null)
              IconButton(
                tooltip: l10n.dailyBatchApplyToSelectionTooltip,
                onPressed:
                    exporting || !dayPlan.hasSelection ? null : onApplySelection,
                icon: const Icon(Icons.checklist_rtl_outlined, size: 18),
              ),
          ],
        ),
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
    final dayLabel =
        DateFormat('d MMM E', 'tr').format(DateTime.parse(plan.date));
    final hasAnyCards =
        plan.currentCards.isNotEmpty || plan.previousCards.isNotEmpty;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        dense: true,
        onTap: hasAnyCards ? onEdit : null,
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
          plan.hasSelection
              ? l10n.dailyBatchGroupStats(
                  plan.selectedCurrentIds.length,
                  plan.selectedPreviousIds.length,
                  plan.uniqueSelectedPeople.length,
                )
              : l10n.dailyBatchGroupEmpty,
        ),
        trailing:
            hasAnyCards ? const Icon(Icons.edit_outlined, size: 18) : null,
      ),
    );
  }
}
