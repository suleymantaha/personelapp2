import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/team_analytics.dart';

class MonthlyPeriodSelector extends StatelessWidget {
  const MonthlyPeriodSelector(
      {super.key, required this.filter, this.onChanged});
  final AnalyticsFilter filter;
  final ValueChanged<AnalyticsFilter>? onChanged;
  void _select(DateTime month) => onChanged?.call(AnalyticsFilter(
      start: DateFormat('yyyy-MM-dd').format(DateTime(month.year, month.month)),
      end: DateFormat('yyyy-MM-dd')
          .format(DateTime(month.year, month.month + 1, 0)),
      teamId: filter.teamId,
      duty: filter.duty,
      status: filter.status));
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = analyticsDate(filter.start);
    final sameMonth =
        filter.start.substring(0, 7) == filter.end.substring(0, 7);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
      IconButton(
          tooltip: l10n.monthlyPeriodPreviousMonthTooltip,
          onPressed: onChanged == null
              ? null
              : () => _select(DateTime(start.year, start.month - 1)),
          icon: const Icon(Icons.chevron_left)),
      TextButton(
          onPressed: onChanged == null
              ? null
              : () async {
                  final chosen = await showDatePicker(
                      context: context,
                      initialDate: start,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2200),
                      helpText: l10n.monthlyPeriodPickerHelpText);
                  if (chosen != null && context.mounted) _select(chosen);
                },
          child: Text(sameMonth
              ? DateFormat('MM.yyyy').format(start)
              : l10n.monthlyPeriodSelectedRangeLabel)),
      IconButton(
          tooltip: l10n.monthlyPeriodNextMonthTooltip,
          onPressed: onChanged == null
              ? null
              : () => _select(DateTime(start.year, start.month + 1)),
          icon: const Icon(Icons.chevron_right)),
    ]);
  }
}
