import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import '../domain/analytics_command_cockpit.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import 'ledger_cell_detail_sheet.dart';
import 'widgets/team_duty_matrix_cells.dart';

class TeamDutyMatrixTab extends StatelessWidget {
  const TeamDutyMatrixTab({
    super.key,
    required this.ledger,
    this.cockpit,
  });

  final PeriodDutyLedger ledger;
  final AnalyticsCommandCockpit? cockpit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final outside =
        (cockpit ?? AnalyticsCommandCockpit.fromLedger(ledger)).outsideTeam;

    if ((ledger.teams.isEmpty && outside == null) || ledger.duties.isEmpty) {
      return Card(
        key: const ValueKey('team-duty-cross-matrix'),
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(l10n.analyticsMatrixEmptyDuties)),
        ),
      );
    }

    final maxCellX = ledger.teams
        .expand((t) => t.cellsByDuty.values.map((c) => c.xDays))
        .fold<int>(1, math.max);

    final outsideCellsByDuty = <String, Set<(int, String)>>{};
    if (outside != null) {
      for (final occ in outside.occurrences) {
        final cells = outsideCellsByDuty.putIfAbsent(occ.duty, () => {});
        for (final entry in occ.entries) {
          for (final d in occ.coveredDates) {
            if (entry.coveredDates.contains(d)) {
              cells.add((entry.personnelId, d));
            }
          }
        }
      }
    }
    final outsideByDuty = {
      for (final item in outsideCellsByDuty.entries)
        item.key: item.value.length,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const ValueKey('team-duty-cross-matrix'),
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.monthlyReportTeamDutyMatrixTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.analyticsMatrixHeaderHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    border: TableBorder.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    columnWidths: {
                      0: const FixedColumnWidth(130),
                      for (var i = 0; i < ledger.duties.length; i++)
                        i + 1: const FixedColumnWidth(120),
                      ledger.duties.length + 1: const FixedColumnWidth(120),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.55,
                          ),
                        ),
                        children: [
                          TeamDutyMatrixCells.headerCell(
                            context,
                            l10n.monthlyReportColTeam,
                          ),
                          for (final col in ledger.duties)
                            TeamDutyMatrixCells.dutyHeaderCell(
                              context,
                              col,
                              countFmt,
                              isDark,
                            ),
                          TeamDutyMatrixCells.headerCell(
                            context,
                            l10n.monthlyReportColTotal,
                          ),
                        ],
                      ),
                      for (final team in ledger.teams)
                        TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(9),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    team.teamName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    l10n.analyticsPeopleFormattedCount(
                                      '${team.rosterCount}',
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (final col in ledger.duties)
                              TeamDutyMatrixCells.valueCell(
                                context,
                                team: team,
                                duty: col.duty,
                                cell: team.cellsByDuty[col.duty],
                                maxCellX: maxCellX,
                                countFmt: countFmt,
                                isDark: isDark,
                              ),
                            TeamDutyMatrixCells.rowTotalCell(
                              context,
                              team,
                              countFmt,
                              avgFmt,
                            ),
                          ],
                        ),
                      if (outside != null)
                        _buildOutsideRow(
                          context,
                          outside: outside,
                          outsideByDuty: outsideByDuty,
                          countFmt: countFmt,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          key: const ValueKey('matrix-watch-roster-card'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          color: scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            onTap: () => AppNavigator.toWatchRoster(
              context,
              initialMonth: analyticsDate(ledger.start),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Icon(Icons.schedule_outlined, size: 18, color: scheme.primary),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.analyticsMatrixWatchRosterCardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.analyticsMatrixWatchRosterCardAction,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildOutsideRow(
    BuildContext context, {
    required OutsideTeamSummary outside,
    required Map<String, int> outsideByDuty,
    required NumberFormat countFmt,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TableRow(
      decoration: BoxDecoration(color: scheme.surfaceContainerLowest),
      children: [
        Padding(
          padding: const EdgeInsets.all(9),
          child: Text(
            l10n.analyticsMatrixOutsideTeamRow,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final col in ledger.duties)
          Padding(
            padding: const EdgeInsets.all(9),
            child: Text(
              (outsideByDuty[col.duty] ?? 0) == 0
                  ? '—'
                  : l10n.analyticsXCountValue(
                      countFmt.format(outsideByDuty[col.duty]!),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: (outsideByDuty[col.duty] ?? 0) == 0
                    ? FontWeight.w400
                    : FontWeight.w700,
                color: (outsideByDuty[col.duty] ?? 0) == 0
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.5)
                    : scheme.onSurface,
              ),
            ),
          ),
        InkWell(
          key: const ValueKey('matrix-outside-team-row'),
          onTap: () => showLedgerCellDetailSheet(
            context,
            title: l10n.analyticsOutsideTeamSheetTitle,
            occurrences: outside.occurrences,
            totalXDays: outside.totalXDays,
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Text(
              l10n.analyticsXCountValue(countFmt.format(outside.totalXDays)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
