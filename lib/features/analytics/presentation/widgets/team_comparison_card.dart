import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../../domain/analytics_command_cockpit.dart';
import '../../domain/period_duty_ledger.dart';
import '../team_detail_sheet.dart';
import 'team_calendar_launcher.dart';
import 'team_dual_scale_bar.dart';

const Color kTeamDeployBarLight = Color(0xFF4F46E5);
const Color kTeamDeployBarDark = Color(0xFF818CF8);
const Color kIndivWatchBarLight = Color(0xFFD97706);
const Color kIndivWatchBarDark = Color(0xFFF59E0B);
const Color kRecommendedBorderLight = Color(0xFF2E7D32);
const Color kRecommendedBorderDark = Color(0xFF81C784);

class TeamComparisonCard extends StatelessWidget {
  const TeamComparisonCard({
    super.key,
    required this.team,
    required this.members,
    required this.snapshot,
    required this.maxScaleAvgX,
    required this.unitAverageX,
    required this.periodStart,
    this.isRecommended = false,
  });

  final LedgerTeamRow team;
  final List<LedgerPersonRow> members;
  final SquadCommandSnapshot snapshot;
  final double maxScaleAvgX;
  final double unitAverageX;
  final String periodStart;
  final bool isRecommended;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final scaleDenom = math.max(
      1,
      team.teamDutyXDays + team.individualDutyXDays,
    );
    final teamShare = team.totalXDays == 0
        ? 0.0
        : (team.teamDutyXDays / scaleDenom).clamp(0.0, 1.0);
    final borderColor = isRecommended
        ? (isDark ? kRecommendedBorderDark : kRecommendedBorderLight)
            .withValues(alpha: 0.65)
        : scheme.outlineVariant;

    return Card(
      key: ValueKey('team-compare-card-${team.teamId}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: isRecommended ? 1.4 : 1.0),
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
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.teamName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _statusMeta(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (snapshot.near20XCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        l10n.analyticsTeamNear20XBadge(snapshot.near20XCount),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.analyticsXCountValue(
                        avgFmt.format(team.averageXPerPerson),
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey('team-cal-${team.teamId}'),
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    constraints: const BoxConstraints.tightFor(
                      width: 32,
                      height: 32,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: l10n.personnelXTeamMonthlyCalendarTooltip,
                    onPressed: () => openAnalyticsTeamCalendar(
                      context,
                      team: team,
                      periodStart: periodStart,
                    ),
                    icon: Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TeamDualScaleBar(
                key: ValueKey('team-dual-bar-${team.teamId}'),
                teamAvgX: team.averageXPerPerson,
                teamDeployShareRatio: teamShare,
                unitAverageX: unitAverageX,
                maxScaleAvgX: maxScaleAvgX,
                teamDeployColor:
                    isDark ? kTeamDeployBarDark : kTeamDeployBarLight,
                individualWatchColor:
                    isDark ? kIndivWatchBarDark : kIndivWatchBarLight,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      team.totalXDays == 0
                          ? l10n.analyticsTeamCardNoDutyYet
                          : l10n.analyticsTeamDualFooter(
                              countFmt.format(team.teamDutyXDays),
                              team.teamOccurrenceCount,
                              countFmt.format(team.individualDutyXDays),
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.analyticsTeamRosterAction,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusMeta(BuildContext context) {
    final l10n = context.l10n;
    if ((snapshot.restDays ?? 0) > 0) {
      return l10n.analyticsTeamCardAvailAndRest(
        snapshot.availableCount,
        snapshot.rosterCount,
        snapshot.restDays!,
      );
    }
    if (snapshot.lastDuty != null) {
      return l10n.analyticsTeamCardAvailAndDuty(
        snapshot.availableCount,
        snapshot.rosterCount,
        snapshot.lastDuty!,
      );
    }
    return l10n.analyticsTeamCardAvailOnly(
      snapshot.availableCount,
      snapshot.rosterCount,
    );
  }
}
