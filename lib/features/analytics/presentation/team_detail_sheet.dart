import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';
import 'widgets/team_sheet_sections.dart';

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

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      key: const ValueKey('team-detail-sheet'),
      expand: false,
      initialChildSize: 0.80,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, controller) {
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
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
              '${l10n.analyticsTeamCardScaleSplit(countFmt.format(team.teamDutyXDays), team.teamOccurrenceCount, countFmt.format(team.individualDutyXDays), team.individualOccurrenceCount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (team.dutyXDays.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.analyticsTeamSheetDutiesHeader(team.dutyXDays.length),
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.analyticsTeamSheetDutyTapHint,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              TeamSheetAlignedDutyGrid(
                team: team,
                countFmt: countFmt,
                isDark: isDark,
              ),
            ],
            const SizedBox(height: 16),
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
                      TeamSheetAlignedRosterRow(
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
          ],
        );
      },
    ),
  );
}
