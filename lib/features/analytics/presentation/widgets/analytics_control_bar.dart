import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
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

  bool _isFullSingleMonth(AnalyticsFilter filter) {
    final s = analyticsDate(filter.start);
    final e = analyticsDate(filter.end);
    final first = DateTime(s.year, s.month, 1);
    final last = DateTime(s.year, s.month + 1, 0);
    return s.year == e.year &&
        s.month == e.month &&
        s.day == first.day &&
        e.day == last.day;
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
    onFilterChanged(AnalyticsFilter(start: filter.start, end: filter.end));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filter = data.filter;
    final startD = analyticsDate(filter.start);
    final periodText = filter.start == filter.end
        ? DateFormat('dd.MM.yyyy').format(startD)
        : _isFullSingleMonth(filter)
            ? (DateFormat.localeExists('tr_TR')
                ? DateFormat('MMMM yyyy', 'tr_TR').format(startD)
                : DateFormat('MM.yyyy').format(startD))
            : '${filter.start} — ${filter.end}';
    final hasActiveFilters = filter.teamId != null ||
        filter.duty != null ||
        filter.status != AssignmentStatus.onaylandi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                MonthlyPeriodSelector(
                  filter: filter,
                  onChanged: onFilterChanged,
                ),
                Text(
                  periodText,
                  key: const ValueKey('analytics-selected-period'),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!_isCurrentMonth(filter))
                  InkWell(
                    key: const ValueKey('analytics-this-month'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _resetToCurrentMonth(filter),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.analyticsResetToThisMonth,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            _ScaleSegmentedPill(
              scaleFilter: scaleFilter,
              onChanged: onScaleChanged,
            ),
          ],
        ),
        if (hasActiveFilters)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  [
                    if (filter.teamId != null)
                      data.teams[filter.teamId] ??
                          l10n.analyticsSelectedTeamFallback,
                    if (filter.duty != null) filter.duty!,
                    if (filter.status != AssignmentStatus.onaylandi)
                      filter.status == AssignmentStatus.beklemede
                          ? l10n.analyticsStatusPending
                          : l10n.analyticsStatusRejected,
                  ].join(' · '),
                  key: const ValueKey('analytics-active-filters'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                InkWell(
                  key: const ValueKey('analytics-clear-filters'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _clearAttributeFilters(filter),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      l10n.analyticsClearFiltersAction,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScaleSegmentedPill extends StatelessWidget {
  const _ScaleSegmentedPill({
    required this.scaleFilter,
    required this.onChanged,
  });

  final DutyScaleFilter scaleFilter;
  final ValueChanged<DutyScaleFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final options = [
      (DutyScaleFilter.all, 'scale-all', l10n.analyticsScaleShortAll),
      (DutyScaleFilter.teamOnly, 'scale-teamOnly', l10n.analyticsScaleShortTeam),
      (
        DutyScaleFilter.individualOnly,
        'scale-individualOnly',
        l10n.analyticsScaleShortIndividual,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final opt in options)
            InkWell(
              key: ValueKey(opt.$2),
              borderRadius: BorderRadius.circular(8),
              onTap: () => onChanged(opt.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: scaleFilter == opt.$1
                      ? scheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  opt.$3,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scaleFilter == opt.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: scaleFilter == opt.$1
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
