import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';
import 'personnel_x_view.dart';
import 'widgets/personnel_x_duty_legend_bar.dart';
import 'widgets/personnel_x_person_card.dart';

enum _WorkloadSortMode { highLoad, lowOrZero, streak, byTeam }

class PersonnelWorkloadTab extends StatefulWidget {
  const PersonnelWorkloadTab({super.key, required this.ledger});

  final PeriodDutyLedger ledger;

  @override
  State<PersonnelWorkloadTab> createState() => _PersonnelWorkloadTabState();
}

class _PersonnelWorkloadTabState extends State<PersonnelWorkloadTab> {
  _WorkloadSortMode _mode = _WorkloadSortMode.highLoad;
  String _query = '';

  List<PersonnelXRow> _filteredAndSorted(AnalyticsExecutiveSummary summary) {
    final normalized = _query.trim().toUpperCase().replaceAll('İ', 'I');
    var list = summary.personnel.where((p) {
      if (normalized.isEmpty) return true;
      final name = p.personnelName.toUpperCase().replaceAll('İ', 'I');
      final team = p.teamName.toUpperCase().replaceAll('İ', 'I');
      return name.contains(normalized) || team.contains(normalized);
    }).toList();

    switch (_mode) {
      case _WorkloadSortMode.highLoad:
        list.sort((a, b) {
          final byX = b.xDays.compareTo(a.xDays);
          return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
        });
      case _WorkloadSortMode.lowOrZero:
        list.sort((a, b) {
          final byX = a.xDays.compareTo(b.xDays);
          if (byX != 0) return byX;
          final byAvail = b.availableDays.compareTo(a.availableDays);
          return byAvail != 0
              ? byAvail
              : a.personnelName.compareTo(b.personnelName);
        });
      case _WorkloadSortMode.streak:
        list = list.where((p) => p.maxConsecutiveXDays >= 4).toList()
          ..sort((a, b) {
            final byStreak =
                b.maxConsecutiveXDays.compareTo(a.maxConsecutiveXDays);
            return byStreak != 0
                ? byStreak
                : b.xDays.compareTo(a.xDays);
          });
      case _WorkloadSortMode.byTeam:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final summary = AnalyticsExecutiveSummary.fromLedger(widget.ledger);
    final people = _filteredAndSorted(summary);
    final maxScale = summary.personnel.fold<int>(
      summary.totalDays,
      (m, p) => math.max(m, p.xDays + p.leaveDays),
    );
    final legendDuties = summary.duties.map((d) => d.duty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final opt in [
                (
                  _WorkloadSortMode.highLoad,
                  'person-filter-high',
                  l10n.analyticsPersonFilterHigh,
                ),
                (
                  _WorkloadSortMode.lowOrZero,
                  'person-filter-low',
                  l10n.analyticsPersonFilterLow,
                ),
                (
                  _WorkloadSortMode.streak,
                  'person-filter-streak',
                  l10n.analyticsPersonFilterStreak,
                ),
                (
                  _WorkloadSortMode.byTeam,
                  'person-filter-grouped',
                  l10n.analyticsPersonFilterByTeam,
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    key: ValueKey(opt.$2),
                    visualDensity: VisualDensity.compact,
                    label: Text(opt.$3),
                    selected: _mode == opt.$1,
                    selectedColor: scheme.secondaryContainer,
                    checkmarkColor: scheme.onSecondaryContainer,
                    onSelected: (_) => setState(() => _mode = opt.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('person-workload-search'),
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: l10n.analyticsPersonSearchHint,
            prefixIcon: const Icon(Icons.search_rounded, size: 19),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_mode == _WorkloadSortMode.byTeam)
          PersonnelXView(summary: summary, showMatrixButton: true)
        else ...[
          if (legendDuties.isNotEmpty) ...[
            PersonnelXDutyLegendBar(duties: legendDuties),
            const SizedBox(height: 10),
          ],
          if (people.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  _mode == _WorkloadSortMode.streak
                      ? l10n.analyticsPersonStreakFilterEmpty
                      : l10n.personnelXNoRecordsInPeriod,
                ),
              ),
            )
          else
            for (var i = 0; i < people.length; i++)
              PersonnelXPersonCard(
                rank: i + 1,
                person: people[i],
                maxScale: maxScale,
                countFmt: countFmt,
                isDark: isDark,
                showTeamSubtitle: true,
                onTap: () => PersonnelCalendarSheet.show(
                  context,
                  personSummary: people[i],
                  initialMonth: analyticsDate(widget.ledger.start),
                ),
              ),
        ],
      ],
    );
  }
}
