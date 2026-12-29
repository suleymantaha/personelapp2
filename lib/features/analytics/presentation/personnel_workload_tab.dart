import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import '../domain/analytics_command_cockpit.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';
import 'personnel_x_view.dart';
import 'widgets/personnel_x_duty_legend_bar.dart';
import 'widgets/personnel_x_person_card.dart';

enum WorkloadSortMode { highLoad, near20X, streak, lowOrZero, byTeam }

class PersonnelWorkloadTab extends StatefulWidget {
  const PersonnelWorkloadTab({
    super.key,
    required this.ledger,
    this.initialMode = WorkloadSortMode.highLoad,
    this.modeTrigger = 0,
  });

  final PeriodDutyLedger ledger;
  final WorkloadSortMode initialMode;
  final int modeTrigger;

  @override
  State<PersonnelWorkloadTab> createState() => _PersonnelWorkloadTabState();
}

class _PersonnelWorkloadTabState extends State<PersonnelWorkloadTab> {
  late WorkloadSortMode _mode = widget.initialMode;
  String _query = '';

  @override
  void didUpdateWidget(covariant PersonnelWorkloadTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMode != widget.initialMode ||
        oldWidget.modeTrigger != widget.modeTrigger) {
      _mode = widget.initialMode;
    }
  }

  List<PersonnelXRow> _filteredAndSorted(AnalyticsExecutiveSummary summary) {
    final normalized = TurkishStringNormalizer.foldAscii(_query.trim());
    var list = summary.personnel.where((p) {
      if (normalized.isEmpty) return true;
      final name = TurkishStringNormalizer.foldAscii(p.personnelName);
      final team = TurkishStringNormalizer.foldAscii(p.teamName);
      return name.contains(normalized) || team.contains(normalized);
    }).toList();

    switch (_mode) {
      case WorkloadSortMode.highLoad:
        list.sort((a, b) {
          final byX = b.xDays.compareTo(a.xDays);
          return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
        });
      case WorkloadSortMode.near20X:
        list = list.where((p) => p.xDays >= kNear20XThreshold).toList()
          ..sort((a, b) {
            final byX = b.xDays.compareTo(a.xDays);
            return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
          });
      case WorkloadSortMode.lowOrZero:
        list.sort((a, b) {
          final byX = a.xDays.compareTo(b.xDays);
          if (byX != 0) return byX;
          final byAvail = b.availableDays.compareTo(a.availableDays);
          return byAvail != 0
              ? byAvail
              : a.personnelName.compareTo(b.personnelName);
        });
      case WorkloadSortMode.streak:
        list = list.where((p) => p.maxConsecutiveXDays >= 4).toList()
          ..sort((a, b) {
            final byStreak =
                b.maxConsecutiveXDays.compareTo(a.maxConsecutiveXDays);
            return byStreak != 0 ? byStreak : b.xDays.compareTo(a.xDays);
          });
      case WorkloadSortMode.byTeam:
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
    final near20Count = summary.personnel
        .where((p) => p.xDays >= kNear20XThreshold)
        .length;
    final people = _filteredAndSorted(summary);
    final maxScale = summary.personnel.fold<int>(
      summary.totalDays,
      (m, p) => math.max(m, p.xDays + p.leaveDays),
    );
    final legendDuties = summary.duties.map((d) => d.duty).toList();

    final filterOptions = [
      (
        WorkloadSortMode.highLoad,
        'person-filter-high',
        l10n.analyticsPersonFilterHigh,
      ),
      (
        WorkloadSortMode.near20X,
        'person-filter-near20x',
        l10n.analyticsPersonFilterNear20X(near20Count),
      ),
      (
        WorkloadSortMode.streak,
        'person-filter-streak',
        l10n.analyticsPersonFilterStreak,
      ),
      (
        WorkloadSortMode.lowOrZero,
        'person-filter-low',
        l10n.analyticsPersonFilterLow,
      ),
      (
        WorkloadSortMode.byTeam,
        'person-filter-grouped',
        l10n.analyticsPersonFilterByTeam,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final opt in filterOptions)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    key: ValueKey(opt.$2),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _mode = opt.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _mode == opt.$1
                            ? (opt.$1 == WorkloadSortMode.near20X
                                ? scheme.errorContainer
                                : scheme.primaryContainer)
                            : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _mode == opt.$1
                              ? (opt.$1 == WorkloadSortMode.near20X
                                  ? scheme.error
                                  : scheme.primary)
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        opt.$3,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _mode == opt.$1
                              ? (opt.$1 == WorkloadSortMode.near20X
                                  ? scheme.onErrorContainer
                                  : scheme.onPrimaryContainer)
                              : scheme.onSurfaceVariant,
                          fontWeight: _mode == opt.$1
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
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
        if (_mode == WorkloadSortMode.byTeam)
          PersonnelXView(
            summary: summary,
            showMatrixButton: true,
            searchQuery: _query,
          )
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
                  switch (_mode) {
                    WorkloadSortMode.near20X => l10n.analyticsPersonNear20XEmpty,
                    WorkloadSortMode.streak =>
                      l10n.analyticsPersonStreakFilterEmpty,
                    _ => l10n.personnelXNoRecordsInPeriod,
                  },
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
