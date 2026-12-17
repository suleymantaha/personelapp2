import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../domain/period_duty_ledger.dart';
import 'ledger_cell_detail_sheet.dart';

class TeamDutyMatrixTab extends StatelessWidget {
  const TeamDutyMatrixTab({super.key, required this.ledger});

  final PeriodDutyLedger ledger;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');

    if (ledger.teams.isEmpty || ledger.duties.isEmpty) {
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

    return Card(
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
                  0: const FixedColumnWidth(132),
                  for (var i = 0; i < ledger.duties.length; i++)
                    i + 1: const FixedColumnWidth(124),
                  ledger.duties.length + 1: const FixedColumnWidth(122),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.55,
                      ),
                    ),
                    children: [
                      _headerCell(context, l10n.monthlyReportColTeam),
                      for (final col in ledger.duties)
                        _dutyHeaderCell(context, col, countFmt, isDark),
                      _headerCell(context, l10n.monthlyReportColTotal),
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
                          _valueCell(
                            context,
                            team: team,
                            duty: col.duty,
                            cell: team.cellsByDuty[col.duty],
                            maxCellX: maxCellX,
                            countFmt: countFmt,
                            isDark: isDark,
                          ),
                        _rowTotalCell(context, team, countFmt, avgFmt),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCell(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.all(9),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      );

  Widget _dutyHeaderCell(
    BuildContext context,
    LedgerDutyColumn col,
    NumberFormat countFmt,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final color = DutyColorPalette.colorFor(col.duty, isDark: isDark);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  col.duty,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.analyticsXCountValue(countFmt.format(col.totalXDays)),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _valueCell(
    BuildContext context, {
    required LedgerTeamRow team,
    required String duty,
    required LedgerCell? cell,
    required int maxCellX,
    required NumberFormat countFmt,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (cell == null || cell.xDays == 0) {
      return Padding(
        key: ValueKey('matrix-cell-${team.teamId}-$duty'),
        padding: const EdgeInsets.all(10),
        child: Center(
          child: Text(
            '—',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
      );
    }

    final color = DutyColorPalette.colorFor(duty, isDark: isDark);
    final intensity = (0.08 + (cell.xDays / maxCellX) * 0.26).clamp(0.08, 0.34);

    return InkWell(
      key: ValueKey('matrix-cell-${team.teamId}-$duty'),
      onTap: () => showLedgerCellDetailSheet(
        context,
        title: '${team.teamName} · $duty',
        occurrences: cell.occurrenceList,
        totalXDays: cell.xDays,
      ),
      child: Container(
        color: color.withValues(alpha: intensity),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.analyticsXCountValue(countFmt.format(cell.xDays)),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.analyticsMatrixCellSub(
                cell.occurrences == 0
                    ? cell.occurrenceList.length
                    : cell.occurrences,
                cell.uniquePersonnel,
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowTotalCell(
    BuildContext context,
    LedgerTeamRow team,
    NumberFormat countFmt,
    NumberFormat avgFmt,
  ) {
    final theme = Theme.of(context);
    final allOccs = [
      for (final cell in team.cellsByDuty.values) ...cell.occurrenceList,
    ]..sort((a, b) => b.sourceDate.compareTo(a.sourceDate));

    return InkWell(
      key: ValueKey('matrix-row-total-${team.teamId}'),
      onTap: allOccs.isEmpty
          ? null
          : () => showLedgerCellDetailSheet(
                context,
                title: team.teamName,
                occurrences: allOccs,
                totalXDays: team.totalXDays,
              ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.analyticsXCountValue(countFmt.format(team.totalXDays)),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.analyticsMatrixRowTotalSub(
                team.totalOccurrences,
                avgFmt.format(team.averageXPerPerson),
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
