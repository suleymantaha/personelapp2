import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import '../../domain/period_duty_ledger.dart';
import '../../domain/team_analytics.dart';
import '../team_detail_sheet.dart';
import 'team_duty_breakdown_bar.dart';
import 'team_min_avg_max_bar.dart';

class TeamComparisonCard extends StatelessWidget {
  const TeamComparisonCard({
    super.key,
    required this.team,
    required this.members,
    required this.globalMaxX,
    required this.unitAverageX,
    required this.periodStart,
  });

  final LedgerTeamRow team;
  final List<LedgerPersonRow> members;
  final int globalMaxX;
  final double unitAverageX;
  final String periodStart;

  Future<void> _openTeamCalendar(BuildContext context) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final session = container.read(userSessionProvider);
      if (session?.isAdmin != true) {
        final allowed = session == null
            ? null
            : await container
                .read(personnelRepositoryProvider)
                .currentCommanderTeam(session.username);
        if (allowed != team.teamId) return;
      }
      if (!context.mounted) return;
      final d = analyticsDate(periodStart);
      final calendar = await container
          .read(matrixRepositoryProvider)
          .getTeamMonthlyCalendar(
            timId: team.teamId,
            timAdi: team.teamName,
            year: d.year,
            month: d.month,
          );
      if (!context.mounted) return;
      await TeamDutyCalendarModal.show(context, calendarData: calendar);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.personnelXOpenTeamCalendarFailed(e.toString()),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final aboveUnit =
        unitAverageX > 0 && team.averageXPerPerson > unitAverageX * 1.15;
    final accent = aboveUnit ? scheme.tertiary : scheme.primary;
    final scaleMax = math.max(1, globalMaxX);

    return Card(
      key: ValueKey('team-compare-card-${team.teamId}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        key: ValueKey('team-compare-tap-${team.teamId}'),
        onTap: () => showTeamDetailSheet(
          context,
          team: team,
          members: members,
          periodStart: periodStart,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      team.teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey('team-cal-${team.teamId}'),
                    visualDensity: VisualDensity.compact,
                    tooltip: l10n.personnelXTeamMonthlyCalendarTooltip,
                    onPressed: () => _openTeamCalendar(context),
                    icon: Icon(
                      Icons.calendar_month_outlined,
                      size: 19,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.analyticsTeamCardAvgBadge(
                        avgFmt.format(team.averageXPerPerson),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.analyticsXCountValue(
                        countFmt.format(team.totalXDays),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.analyticsTeamCardRosterLine(
                  team.rosterCount,
                  team.activePersonnelCount,
                  team.zeroDutyCount,
                  team.leaveDays,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.analyticsTeamCardScaleSplit(
                  countFmt.format(team.teamDutyXDays),
                  team.teamOccurrenceCount,
                  countFmt.format(team.individualDutyXDays),
                  team.individualOccurrenceCount,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TeamMinAvgMaxBar(
                minRatio: team.minX / scaleMax,
                avgRatio: team.averageXPerPerson / scaleMax,
                maxRatio: team.maxX / scaleMax,
                benchmarkRatio: unitAverageX / scaleMax,
                accentColor: accent,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.analyticsTeamCardRangeCaption(
                  team.minX,
                  team.maxX,
                  avgFmt.format(unitAverageX),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              if (team.dutyXDays.isEmpty)
                Text(
                  l10n.analyticsTeamCardNoDutyYet,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                TeamDutyBreakdownBar(
                  team: team,
                  countFmt: countFmt,
                  isDark: isDark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
