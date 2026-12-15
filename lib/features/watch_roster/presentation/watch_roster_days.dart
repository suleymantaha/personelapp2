import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/watch_roster.dart';
import 'watch_roster_details.dart';

class WatchRosterDays extends StatefulWidget {
  const WatchRosterDays({super.key, required this.month, required this.roster});
  final DateTime month;
  final WatchRoster roster;

  @override
  State<WatchRosterDays> createState() => _WatchRosterDaysState();
}

class _WatchRosterDaysState extends State<WatchRosterDays> {
  String? _selected;

  @override
  void didUpdateWidget(covariant WatchRosterDays oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month.year != widget.month.year ||
        oldWidget.month.month != widget.month.month) {
      _selected = null;
    }
  }

  void _open(String date) {
    setState(() => _selected = date);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) =>
          WatchRosterDetails(date: date, roster: widget.roster),
    );
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final first = DateTime(month.year, month.month);
    final offset = first.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = (offset + days + 6) ~/ 7;
    final dates = widget.roster.dates.toSet();
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      key: ValueKey('watch-days-${month.year}-${month.month}'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Column(children: [
              Row(children: [
                for (final label in [
                  context.l10n.weekdayShortMon,
                  context.l10n.weekdayShortTue,
                  context.l10n.weekdayShortWed,
                  context.l10n.weekdayShortThu,
                  context.l10n.weekdayShortFri,
                  context.l10n.weekdayShortSat,
                  context.l10n.weekdayShortSun,
                ])
                  Expanded(
                      child: Center(
                          child: Text(label,
                              style: Theme.of(context).textTheme.labelMedium))),
              ]),
              const SizedBox(height: 8),
              for (var row = 0; row < rows; row++)
                Row(children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(
                        child:
                            _cell(row * 7 + column - offset + 1, days, dates)),
                ]),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.circle, size: 7, color: colors.primary),
          const SizedBox(width: 8),
          Flexible(child: Text(context.l10n.watchRosterApprovedDayLegend)),
        ]),
        if (widget.roster.isEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(context.l10n.watchRosterEmptyMonth,
                  textAlign: TextAlign.center)),
      ]),
    );
  }

  Widget _cell(int day, int days, Set<String> dates) {
    if (day < 1 || day > days) return const SizedBox(height: 52);
    final date = DateTime(widget.month.year, widget.month.month, day)
        .toIso8601String()
        .substring(0, 10);
    final selected = _selected == date;
    final marked = dates.contains(date);
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    return Semantics(
      key: ValueKey('watch-day-$date'),
      button: true,
      onTap: () => _open(date),
      selected: selected,
      label:
          '${date.split('-').reversed.join('.')} ${marked ? context.l10n.watchRosterDayHasRecord : context.l10n.commonNoRecord}',
      child: ExcludeSemantics(
          child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: selected
              ? colors.primary
              : marked
                  ? colors.primaryContainer
                  : colors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _open(date),
            child: SizedBox(
                height: 48,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$day',
                        style: TextStyle(
                            color: foreground, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: marked
                                ? (selected ? colors.onPrimary : colors.primary)
                                : VisualPalette.transparent)),
                  ],
                )),
          ),
        ),
      )),
    );
  }
}
