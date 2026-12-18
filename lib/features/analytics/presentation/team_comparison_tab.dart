import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/analytics_command_cockpit.dart';
import '../domain/period_duty_ledger.dart';
import 'ledger_cell_detail_sheet.dart';
import 'widgets/team_comparison_card.dart';

class TeamComparisonTab extends StatelessWidget {
  const TeamComparisonTab({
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
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final resolvedCockpit =
        cockpit ?? AnalyticsCommandCockpit.fromLedger(ledger);

    if (ledger.teams.isEmpty && resolvedCockpit.outsideTeam == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: Text(l10n.analyticsTeamComparisonEmpty)),
      );
    }

    final membersByTeam = <int, List<LedgerPersonRow>>{};
    for (final person in ledger.personnel) {
      if (person.teamId != null) {
        membersByTeam.putIfAbsent(person.teamId!, () => []).add(person);
      }
    }

    final maxScaleAvgX = math.max(
      1.0,
      math.max(ledger.maxTeamAverageX, ledger.unitAverageX) * 1.12,
    );
    final recommendedTeamId = resolvedCockpit.recommendation?.team.teamId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ledger.teams.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 4,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _LegendItem(
                      color:
                          isDark ? kTeamDeployBarDark : kTeamDeployBarLight,
                      label: l10n.analyticsLegendTeamDeploy,
                    ),
                    _LegendItem(
                      color:
                          isDark ? kIndivWatchBarDark : kIndivWatchBarLight,
                      label: l10n.analyticsLegendIndividualWatch,
                    ),
                  ],
                ),
                Text(
                  l10n.analyticsLegendUnitBenchmark(
                    avgFmt.format(ledger.unitAverageX),
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final scaled = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
              final twoCols = !scaled && constraints.maxWidth >= 900;
              Widget buildCard(LedgerTeamRow team) {
                final snap = resolvedCockpit.snapshotForTeam(team.teamId) ??
                    SquadCommandSnapshot(
                      teamId: team.teamId,
                      rosterCount: team.rosterCount,
                      availableCount: team.rosterCount,
                      near20XCount: 0,
                      streak4PlusCount: 0,
                      lastActiveDate: null,
                      lastDuty: null,
                      restDays: null,
                    );
                return TeamComparisonCard(
                  team: team,
                  members: membersByTeam[team.teamId] ?? const [],
                  snapshot: snap,
                  maxScaleAvgX: maxScaleAvgX,
                  unitAverageX: ledger.unitAverageX,
                  periodStart: ledger.start,
                  isRecommended: recommendedTeamId == team.teamId,
                );
              }

              if (!twoCols) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final team in ledger.teams)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: buildCard(team),
                      ),
                  ],
                );
              }

              final colWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final team in ledger.teams)
                    SizedBox(width: colWidth, child: buildCard(team)),
                ],
              );
            },
          ),
        ],
        if (resolvedCockpit.outsideTeam case final outside?)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Card(
              key: const ValueKey('outside-team-summary-card'),
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              color: scheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              child: InkWell(
                onTap: outside.occurrences.isEmpty
                    ? null
                    : () => showLedgerCellDetailSheet(
                          context,
                          title: l10n.analyticsOutsideTeamSheetTitle,
                          occurrences: outside.occurrences,
                          totalXDays: outside.totalXDays,
                        ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.analyticsOutsideTeamCardTitle(
                            outside.personnelCount,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.analyticsOutsideTeamCardValue(
                          countFmt.format(outside.totalXDays),
                          avgFmt.format(outside.averageXPerPerson),
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (outside.occurrences.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      );
}
