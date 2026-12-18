import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../../domain/analytics_command_cockpit.dart';
import '../../domain/period_duty_ledger.dart';
import '../ledger_cell_detail_sheet.dart';

class TeamSheetAlignedDutyGrid extends StatelessWidget {
  const TeamSheetAlignedDutyGrid({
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
    final scheme = theme.colorScheme;
    final entries = team.dutyXDays.entries.toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaled = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
        final cols = (!scaled && constraints.maxWidth >= 310) ? 2 : 1;
        final tileWidth = (constraints.maxWidth - (cols - 1) * 8) / cols;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in entries)
              if (team.cellsByDuty[entry.key] case final cell?)
                SizedBox(
                  width: tileWidth,
                  child: Material(
                    color: scheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey(
                        'team-duty-chip-${team.teamId}-${entry.key}',
                      ),
                      onTap: () => showLedgerCellDetailSheet(
                        context,
                        title: '${team.teamName} · ${entry.key}',
                        occurrences: cell.occurrenceList,
                        totalXDays: cell.xDays,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: DutyColorPalette.colorFor(
                                  entry.key,
                                  isDark: isDark,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                entry.key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.analyticsXCountValue(
                                countFmt.format(entry.value),
                              ),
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
                ),
          ],
        );
      },
    );
  }
}

class TeamSheetAlignedRosterRow extends StatelessWidget {
  const TeamSheetAlignedRosterRow({
    super.key,
    required this.sequence,
    required this.member,
    required this.countFmt,
    required this.onTap,
  });

  final int sequence;
  final LedgerPersonRow member;
  final NumberFormat countFmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final near20 = member.xDays >= kNear20XThreshold;
    final breakdown = member.dutyXDays.entries
        .take(3)
        .map((e) => l10n.personnelXBreakdownDayItem(e.key, e.value))
        .join(' · ');
    final metaParts = <String>[
      if (member.rank.trim().isNotEmpty) member.rank.trim(),
      if (breakdown.isNotEmpty) breakdown,
      if (member.leaveDays > 0) l10n.personnelXLeaveShort(member.leaveDays),
    ];

    return InkWell(
      key: ValueKey('team-sheet-person-${member.personnelId}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$sequence.',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.personnelName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (metaParts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      metaParts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (near20) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.analyticsNear20XAlertChip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 54),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: member.xDays == 0
                      ? scheme.surfaceContainerHighest
                      : near20
                          ? scheme.errorContainer
                          : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.analyticsXCountValue(countFmt.format(member.xDays)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: member.xDays == 0
                        ? scheme.onSurfaceVariant
                        : near20
                            ? scheme.onErrorContainer
                            : scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
