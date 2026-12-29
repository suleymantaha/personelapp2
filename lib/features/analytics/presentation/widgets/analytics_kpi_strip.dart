import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../../domain/analytics_command_cockpit.dart';
import '../../domain/period_duty_ledger.dart';
import '../../domain/x_day_insights.dart';
import 'analytics_warnings_sheet.dart';

class AnalyticsKpiStrip extends StatelessWidget {
  const AnalyticsKpiStrip({
    super.key,
    required this.ledger,
    this.cockpit,
    this.onInspectPersonnelWarnings,
  });

  final PeriodDutyLedger ledger;
  final AnalyticsCommandCockpit? cockpit;
  final VoidCallback? onInspectPersonnelWarnings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final resolved = cockpit ?? AnalyticsCommandCockpit.fromLedger(ledger);
    final rec = resolved.recommendation;

    final warnings = <String>[
      if (resolved.exceptions.near20XCount > 0)
        l10n.analyticsPersonFilterNear20X(resolved.exceptions.near20XCount),
      ...ledger.anomalies,
    ];

    final eyebrow = rec != null
        ? l10n.analyticsCommandRecEyebrow
        : l10n.analyticsCommandOverviewEyebrow;
    final headline = rec != null
        ? l10n.analyticsCommandRecHeadline(
            rec.team.teamName,
            avgFmt.format(rec.team.averageXPerPerson),
          )
        : l10n.analyticsCommandOverviewHeadline(
            avgFmt.format(ledger.unitAverageX),
            ledger.balanceScore,
          );
    final subtitle = rec != null
        ? _recSubtitle(context, rec)
        : l10n.analyticsCommandOverviewSub(
            countFmt.format(ledger.totalXDays),
            countFmt.format(ledger.totalOccurrences),
            countFmt.format(ledger.activePersonnelCount),
            countFmt.format(ledger.rosterCount),
          );
    final balanceColor = ledger.balanceScore >= kBalanceScoreGood
        ? scheme.primary
        : ledger.balanceScore >= kBalanceScoreModerate
            ? scheme.tertiary
            : scheme.error;

    return Container(
      key: const ValueKey('analytics-kpi-strip'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer.withValues(alpha: isDark ? 0.65 : 0.55),
            isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: scheme.primary.withValues(alpha: isDark ? 0.45 : 0.30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 10),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Column(
                  key: ValueKey(
                    rec != null
                        ? 'analytics-command-recommendation'
                        : 'analytics-command-overview',
                  ),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      headline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (warnings.isNotEmpty)
                  InkWell(
                    key: const ValueKey('analytics-insights-strip'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => showAnalyticsWarningsSheet(
                      context,
                      warnings: warnings,
                      onInspectPersonnel: onInspectPersonnelWarnings,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: scheme.error.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        l10n.analyticsCommandWarningsPill(warnings.length),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 6,
              children: [
                _metric(
                  context,
                  l10n.analyticsCommandMetricUnitAvg,
                  l10n.analyticsXCountValue(avgFmt.format(ledger.unitAverageX)),
                  scheme.onSurface,
                ),
                _metric(
                  context,
                  l10n.analyticsCommandMetricBalance,
                  l10n.analyticsCommandMetricBalanceVal(
                    ledger.balanceScore,
                    ledger.balanceLabel,
                  ),
                  balanceColor,
                ),
                _metric(
                  context,
                  l10n.analyticsCommandMetricRoster,
                  '${countFmt.format(ledger.activePersonnelCount)} / ${countFmt.format(ledger.rosterCount)}',
                  scheme.onSurface,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _recSubtitle(BuildContext context, SquadDutyRecommendation rec) {
    final l10n = context.l10n;
    if (rec.hasNoDutiesYet) {
      return l10n.analyticsCommandRecSubNoDuty(
        rec.availableCount,
        rec.rosterCount,
      );
    }
    if ((rec.restDays ?? 0) > 0) {
      return l10n.analyticsCommandRecSubRest(
        rec.restDays!,
        rec.availableCount,
        rec.rosterCount,
      );
    }
    return l10n.analyticsCommandRecSubActiveToday(
      rec.availableCount,
      rec.rosterCount,
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    Color valueColor,
  ) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        children: [
          TextSpan(text: '$label: '),
          TextSpan(
            text: value,
            style: TextStyle(color: valueColor, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
