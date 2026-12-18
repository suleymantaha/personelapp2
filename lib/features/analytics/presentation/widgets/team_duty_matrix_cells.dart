import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../../domain/period_duty_ledger.dart';
import '../ledger_cell_detail_sheet.dart';

class TeamDutyMatrixCells {
  const TeamDutyMatrixCells._();

  static Widget headerCell(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.all(9),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      );

  static Widget dutyHeaderCell(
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

  static Widget valueCell(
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

  static Widget rowTotalCell(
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
              context.l10n.analyticsXCountValue(
                countFmt.format(team.totalXDays),
              ),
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
