import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../../domain/period_duty_ledger.dart';

class AnalyticsKpiStrip extends StatelessWidget {
  const AnalyticsKpiStrip({super.key, required this.ledger});

  final PeriodDutyLedger ledger;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final effPct = (ledger.effectiveRate * 100).round();
    final balanceColor = ledger.balanceScore >= 75
        ? scheme.primary
        : ledger.balanceScore >= 50
            ? scheme.tertiary
            : scheme.error;

    final cards = [
      (
        Icons.analytics_outlined,
        scheme.primary,
        l10n.analyticsKpiUnitAvgTitle,
        l10n.analyticsXCountValue(avgFmt.format(ledger.unitAverageX)),
        l10n.analyticsKpiUnitAvgSub(
          countFmt.format(ledger.totalXDays),
          countFmt.format(ledger.totalOccurrences),
        ),
      ),
      (
        Icons.speed_rounded,
        balanceColor,
        l10n.analyticsKpiEffectiveLoadTitle,
        l10n.analyticsEffectivePercentValue(effPct),
        l10n.analyticsKpiBalanceSub(ledger.balanceScore, ledger.balanceLabel),
      ),
      (
        Icons.compare_arrows_rounded,
        scheme.secondary,
        l10n.analyticsKpiTeamSpreadTitle,
        l10n.analyticsKpiTeamSpreadValue(
          avgFmt.format(ledger.minTeamAverageX),
          avgFmt.format(ledger.maxTeamAverageX),
        ),
        l10n.analyticsKpiTeamSpreadSub(ledger.teams.length),
      ),
      (
        Icons.groups_2_outlined,
        scheme.tertiary,
        l10n.analyticsKpiRosterTitle,
        l10n.analyticsKpiRosterValue(
          countFmt.format(ledger.activePersonnelCount),
          countFmt.format(ledger.rosterCount),
        ),
        l10n.analyticsKpiRosterSub(
          ledger.zeroDutyCount,
          ledger.totalLeaveDays,
        ),
      ),
    ];

    return Column(
      key: const ValueKey('analytics-kpi-strip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final scaled = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
            final cols = scaled
                ? 1
                : constraints.maxWidth >= 820
                    ? 4
                    : constraints.maxWidth >= 300
                        ? 2
                        : 1;
            final width = (constraints.maxWidth - (cols - 1) * 8) / cols;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in cards)
                  SizedBox(
                    width: width,
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(item.$1, size: 15, color: item.$2),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.$3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item.$4,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: item.$2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.$5,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (ledger.anomalies.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('analytics-insights-strip'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: scheme.tertiary.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.radar_rounded, size: 16, color: scheme.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.analyticsInsightsBanner(
                      ledger.anomalies.length,
                      ledger.anomalies.join(' · '),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
