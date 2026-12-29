import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/utils/turkish_date_helper.dart';
import '../../analytics/domain/team_analytics.dart';
import '../../analytics/presentation/team_analytics_provider.dart';
import '../domain/watch_roster.dart';
import 'watch_roster_days.dart';
import 'watch_export_action.dart';

const _minRosterYear = 1900;
const _maxRosterYear = 9998;

final _watchRosterProvider =
    Provider.autoDispose.family<AsyncValue<WatchRoster>, AnalyticsFilter>(
  (ref, filter) =>
      ref.watch(teamAnalyticsProvider(filter)).whenData(WatchRoster.new),
);

class WatchRosterScreen extends ConsumerStatefulWidget {
  const WatchRosterScreen({super.key, this.initialMonth});
  final DateTime? initialMonth;
  @override
  ConsumerState<WatchRosterScreen> createState() => _WatchRosterScreenState();
}

class _WatchRosterScreenState extends ConsumerState<WatchRosterScreen> {
  late DateTime _month;
  @override
  void initState() {
    super.initState();
    final initial = widget.initialMonth ?? DateTime.now();
    _month = DateTime(initial.year, initial.month);
  }

  Future<void> _chooseMonth() async {
    var year = _month.year;
    var month = _month.month;
    final chosen = await showDialog<DateTime>(
        context: context,
        builder: (context) => StatefulBuilder(
            builder: (context, update) => AlertDialog(
                    title: Text(context.l10n.watchRosterSelectMonthTitle),
                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                                tooltip:
                                    context.l10n.watchRosterPreviousYearTooltip,
                                onPressed: year > _minRosterYear
                                    ? () => update(() => year--)
                                    : null,
                                icon: const Icon(Icons.chevron_left)),
                            Text('$year'),
                            IconButton(
                                tooltip:
                                    context.l10n.watchRosterNextYearTooltip,
                                onPressed: year < _maxRosterYear
                                    ? () => update(() => year++)
                                    : null,
                                icon: const Icon(Icons.chevron_right)),
                          ]),
                      DropdownButton<int>(
                          value: month,
                          isExpanded: true,
                          items: [
                            for (var i = 1; i <= 12; i++)
                              DropdownMenuItem(
                                  value: i,
                                  child: Text(TurkishDateHelper.months[i - 1]))
                          ],
                          onChanged: (value) => update(() => month = value!)),
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(context.l10n.commonCancel)),
                      FilledButton(
                          onPressed: () =>
                              Navigator.pop(context, DateTime(year, month)),
                          child: Text(context.l10n.commonSelect)),
                    ])));
    if (chosen != null && mounted) setState(() => _month = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final filter = AnalyticsFilter(
        start: _month.toIso8601String().substring(0, 10),
        end: DateTime(_month.year, _month.month + 1, 0)
            .toIso8601String()
            .substring(0, 10));
    final data = ref.watch(_watchRosterProvider(filter));
    return Scaffold(
        appBar: AppBar(title: Text(context.l10n.watchRosterAppBarTitle), actions: [
          WatchExportAction(month: _month, roster: data.asData?.value),
        ]),
        body: Column(children: [
          Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                IconButton(
                    key: const ValueKey('watch-previous-month'),
                    tooltip: context.l10n.matrixPreviousMonth,
                    onPressed: _month.year <= _minRosterYear && _month.month == 1
                        ? null
                        : () => setState(() =>
                            _month = DateTime(_month.year, _month.month - 1)),
                    icon: const Icon(Icons.chevron_left)),
                Expanded(
                    child: TextButton(
                        key: const ValueKey('watch-select-month'),
                        onPressed: _chooseMonth,
                        child: Text(
                            '${TurkishDateHelper.months[_month.month - 1]} ${_month.year}',
                            textAlign: TextAlign.center))),
                IconButton(
                    key: const ValueKey('watch-next-month'),
                    tooltip: context.l10n.matrixNextMonth,
                    onPressed: _month.year >= _maxRosterYear && _month.month == 12
                        ? null
                        : () => setState(() =>
                            _month = DateTime(_month.year, _month.month + 1)),
                    icon: const Icon(Icons.chevron_right)),
              ])),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(context.l10n.watchRosterIntroText)),
          Expanded(
              child: data.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(
                child: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(context.l10n.watchRosterLoadFailed),
              TextButton(
                  onPressed: () =>
                      ref.invalidate(teamAnalyticsProvider(filter)),
                  child: Text(context.l10n.commonTryAgain)),
            ]))),
            data: (roster) => WatchRosterDays(month: _month, roster: roster),
          )),
        ]));
  }
}
