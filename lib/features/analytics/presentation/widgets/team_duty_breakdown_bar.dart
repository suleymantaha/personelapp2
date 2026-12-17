import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../../domain/period_duty_ledger.dart';
import '../ledger_cell_detail_sheet.dart';

class TeamDutyBreakdownBar extends StatelessWidget {
  const TeamDutyBreakdownBar({
    super.key,
    required this.team,
    required this.countFmt,
    required this.isDark,
  });

  final LedgerTeamRow team;
  final NumberFormat countFmt;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 9,
            child: Row(
              children: [
                for (final entry in team.dutyXDays.entries)
                  if (entry.value > 0)
                    Expanded(
                      flex: entry.value,
                      child: Container(
                        margin: const EdgeInsets.only(right: 1),
                        color: DutyColorPalette.colorFor(
                          entry.key,
                          isDark: isDark,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final entry in team.dutyXDays.entries)
              if (team.cellsByDuty[entry.key] case final cell?)
                InkWell(
                  key: ValueKey('team-duty-chip-${team.teamId}-${entry.key}'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showLedgerCellDetailSheet(
                    context,
                    title: '${team.teamName} · ${entry.key}',
                    occurrences: cell.occurrenceList,
                    totalXDays: cell.xDays,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: DutyColorPalette.colorFor(
                        entry.key,
                        isDark: isDark,
                      ).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: DutyColorPalette.colorFor(
                          entry.key,
                          isDark: isDark,
                        ).withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '${entry.key} · ${l10n.analyticsXCountValue(countFmt.format(entry.value))}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
