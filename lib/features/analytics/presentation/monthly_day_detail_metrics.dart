import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/monthly_analytics_report.dart';
import 'monthly_personnel_summary.dart';

class MonthlyDayDetailMetrics extends StatelessWidget {
  const MonthlyDayDetailMetrics({super.key, required this.day});
  final MonthlyAnalyticsDay day;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, size) {
        final compact = size.maxWidth < 350 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.4;
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _card(context, compact, people: true)),
          const SizedBox(width: 8),
          Expanded(child: _card(context, compact, people: false)),
        ]);
      });

  Widget _card(BuildContext context, bool compact, {required bool people}) {
    final l10n = context.l10n;
    final title = people
        ? l10n.monthlyDetailUniquePersonnelTitle
        : l10n.monthlyDetailTotalAssignmentsTitle;
    final count = monthlyCount(people ? day.uniquePersonnel : day.assignments);
    final unit =
        people ? l10n.monthlyDetailPersonUnit : l10n.monthlyDetailAssignmentUnit;
    final theme = Theme.of(context);
    final numberStyle = theme.textTheme.headlineSmall?.copyWith(
        color: theme.colorScheme.primary, fontWeight: FontWeight.w700);
    return Semantics(
        container: true,
        excludeSemantics: true,
        label: '$title: $count $unit',
        child: Card(
            key: ValueKey(people
                ? 'monthly-detail-people-count'
                : 'monthly-detail-assignment-count'),
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainerHigh,
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          compact
                              ? (people
                                  ? l10n.monthlyDetailUniquePersonnelCompact
                                  : l10n.monthlyDetailAssignmentCountCompact)
                              : title,
                          style: theme.textTheme.labelMedium),
                      const SizedBox(height: 6),
                      if (compact) ...[
                        Text(count, style: numberStyle),
                        Text(unit, style: theme.textTheme.labelSmall),
                      ] else
                        Text('$count $unit', style: numberStyle),
                    ]))));
  }
}
