import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';
import 'widgets/ledger_occurrence_card.dart';

Future<void> showTeamDetailSheet(
  BuildContext context, {
  required LedgerTeamRow team,
  required List<LedgerPersonRow> members,
  required String periodStart,
}) {
  final orderedMembers = List<LedgerPersonRow>.from(members)
    ..sort(
      (a, b) => compareAnalyticsPersonnelOrder(
        idA: a.personnelId,
        nameA: a.personnelName,
        rankA: a.rank,
        sortOrderA: a.sortOrder,
        idB: b.personnelId,
        nameB: b.personnelName,
        rankB: b.rank,
        sortOrderB: b.sortOrder,
      ),
    );
  final allOccurrences = [
    for (final cell in team.cellsByDuty.values) ...cell.occurrenceList,
  ]..sort((a, b) {
      final byDate = b.sourceDate.compareTo(a.sourceDate);
      return byDate != 0 ? byDate : a.activityId.compareTo(b.activityId);
    });

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      key: const ValueKey('team-detail-sheet'),
      expand: false,
      initialChildSize: 0.80,
      minChildSize: 0.40,
      maxChildSize: 0.95,
      builder: (context, controller) {
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final countFmt = NumberFormat.decimalPattern('tr_TR');
        final avgFmt = NumberFormat('0.0', 'tr_TR');

        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    team.teamName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              '${l10n.analyticsXCountValue(countFmt.format(team.totalXDays))} · '
              '${l10n.analyticsTeamCardAvgBadge(avgFmt.format(team.averageXPerPerson))} · '
              '${l10n.analyticsTeamCardRosterLine(team.rosterCount, team.activePersonnelCount, team.zeroDutyCount, team.leaveDays)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.analyticsTeamSheetRosterHeader(orderedMembers.length),
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 0.4,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.analyticsTeamSheetTapHint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (orderedMembers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.personnelXNoRecordsInPeriod),
              )
            else
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < orderedMembers.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.55),
                        ),
                      _AlignedTeamRosterRow(
                        sequence: i + 1,
                        member: orderedMembers[i],
                        countFmt: countFmt,
                        onTap: () => PersonnelCalendarSheet.show(
                          context,
                          personSummary: PersonnelXRow.fromLedger(
                            orderedMembers[i],
                          ),
                          initialMonth: analyticsDate(periodStart),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (allOccurrences.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                l10n.analyticsTeamSheetOccurrencesHeader(
                  team.totalOccurrences == 0
                      ? allOccurrences.length
                      : team.totalOccurrences,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              for (final occ in allOccurrences)
                LedgerOccurrenceCard(occurrence: occ),
            ],
          ],
        );
      },
    ),
  );
}

class _AlignedTeamRosterRow extends StatelessWidget {
  const _AlignedTeamRosterRow({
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
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 54),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: member.xDays == 0
                      ? scheme.surfaceContainerHighest
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.analyticsXCountValue(countFmt.format(member.xDays)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: member.xDays == 0
                        ? scheme.onSurfaceVariant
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
