import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../../domain/period_duty_ledger.dart';
import '../../domain/team_analytics.dart';
import '../monthly_period_selector.dart';

class AnalyticsControlBar extends StatelessWidget {
  const AnalyticsControlBar({
    super.key,
    required this.data,
    required this.scaleFilter,
    required this.onFilterChanged,
    required this.onScaleChanged,
  });

  final TeamAnalytics data;
  final DutyScaleFilter scaleFilter;
  final ValueChanged<AnalyticsFilter> onFilterChanged;
  final ValueChanged<DutyScaleFilter> onScaleChanged;

  bool _isCurrentMonth(AnalyticsFilter filter) {
    final now = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');
    final start = fmt.format(DateTime(now.year, now.month));
    final end = fmt.format(DateTime(now.year, now.month + 1, 0));
    return filter.start == start && filter.end == end;
  }

  void _resetToCurrentMonth(AnalyticsFilter filter) {
    final now = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');
    onFilterChanged(
      AnalyticsFilter(
        start: fmt.format(DateTime(now.year, now.month)),
        end: fmt.format(DateTime(now.year, now.month + 1, 0)),
        teamId: filter.teamId,
        duty: filter.duty,
        status: filter.status,
      ),
    );
  }

  void _clearAttributeFilters(AnalyticsFilter filter) {
    onFilterChanged(
      AnalyticsFilter(start: filter.start, end: filter.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filter = data.filter;
    final periodText = filter.start == filter.end
        ? DateFormat('dd.MM.yyyy').format(analyticsDate(filter.start))
        : '${filter.start} — ${filter.end}';
    final hasActiveFilters = filter.teamId != null ||
        filter.duty != null ||
        filter.status != 'onaylandi';

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      periodText,
                      key: const ValueKey('analytics-selected-period'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hasActiveFilters)
                      Text(
                        [
                          if (filter.teamId != null)
                            data.teams[filter.teamId] ??
                                l10n.analyticsSelectedTeamFallback,
                          if (filter.duty != null) filter.duty!,
                          if (filter.status != 'onaylandi')
                            filter.status == 'beklemede'
                                ? l10n.analyticsStatusPending
                                : l10n.analyticsStatusRejected,
                        ].join(' · '),
                        key: const ValueKey('analytics-active-filters'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    MonthlyPeriodSelector(
                      filter: filter,
                      onChanged: onFilterChanged,
                    ),
                    if (!_isCurrentMonth(filter))
                      ActionChip(
                        key: const ValueKey('analytics-this-month'),
                        visualDensity: VisualDensity.compact,
                        label: Text(l10n.analyticsResetToThisMonth),
                        onPressed: () => _resetToCurrentMonth(filter),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final option in [
                    (DutyScaleFilter.all, 'scale-all', l10n.analyticsScaleAll),
                    (
                      DutyScaleFilter.teamOnly,
                      'scale-teamOnly',
                      l10n.analyticsScaleTeamOnly,
                    ),
                    (
                      DutyScaleFilter.individualOnly,
                      'scale-individualOnly',
                      l10n.analyticsScaleIndividualOnly,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        key: ValueKey(option.$2),
                        visualDensity: VisualDensity.compact,
                        label: Text(option.$3),
                        selected: scaleFilter == option.$1,
                        selectedColor: scheme.secondaryContainer,
                        checkmarkColor: scheme.onSecondaryContainer,
                        onSelected: (_) => onScaleChanged(option.$1),
                      ),
                    ),
                  if (hasActiveFilters)
                    ActionChip(
                      key: const ValueKey('analytics-clear-filters'),
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.filter_alt_off_outlined, size: 15),
                      label: Text(l10n.analyticsClearFiltersAction),
                      onPressed: () => _clearAttributeFilters(filter),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
