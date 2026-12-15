import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/x_day_summary.dart';

class AnalyticsBalanceHero extends StatelessWidget {
  const AnalyticsBalanceHero({super.key, required this.summary});

  final AnalyticsExecutiveSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final effPct = (summary.effectiveRate * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const ValueKey('analytics-balance-hero'),
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxWidth < 360 ||
                  MediaQuery.textScalerOf(context).scale(1) >= 1.4;
              final gauge = _BalanceGauge(
                score: summary.balanceScore,
                label: summary.balanceLabel,
                compact: compact,
              );
              final metrics = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _metricTile(
                    context,
                    value: l10n.analyticsXCountValue(
                      countFmt.format(summary.totalXDays),
                    ),
                    label: l10n.analyticsHeroTotalXLabel(
                      avgFmt.format(summary.averageXPerPerson),
                    ),
                  ),
                  const Divider(height: 10),
                  _metricTile(
                    context,
                    value: l10n.analyticsHeroTotalTasksValue(
                      countFmt.format(summary.totalTasks),
                    ),
                    label: summary.topDuty == null
                        ? l10n.analyticsHeroActiveTeamsOnly(
                            summary.teams.length,
                          )
                        : l10n.analyticsHeroTeamsAndTopDuty(
                            summary.teams.length,
                            summary.topDuty!,
                          ),
                  ),
                  const Divider(height: 10),
                  _metricTile(
                    context,
                    value: l10n.analyticsEffectivePercentValue(effPct),
                    label: l10n.analyticsHeroEffectiveSublabel(
                      summary.recordedDays,
                      summary.totalDays,
                    ),
                  ),
                ],
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: gauge),
                    const Divider(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _metricTile(
                            context,
                            value: l10n.analyticsXCountValue(
                              countFmt.format(summary.totalXDays),
                            ),
                            label: l10n.analyticsHeroCompactTotalX,
                          ),
                        ),
                        Expanded(
                          child: _metricTile(
                            context,
                            value: countFmt.format(summary.totalTasks),
                            label: l10n.analyticsHeroCompactCompletedTasks,
                          ),
                        ),
                        Expanded(
                          child: _metricTile(
                            context,
                            value: '%$effPct',
                            label: l10n.analyticsHeroCompactEffectiveRate,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 4, child: Center(child: gauge)),
                  Container(
                    width: 1,
                    height: 112,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: theme.colorScheme.outlineVariant,
                  ),
                  Expanded(flex: 6, child: metrics),
                ],
              );
            }),
          ),
        ),
        if (summary.insights.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('analytics-insights-strip'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.colorScheme.tertiary.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.radar_rounded,
                    size: 16, color: theme.colorScheme.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.analyticsInsightsBanner(
                      summary.insights.length,
                      summary.insights.join(' · '),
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

  Widget _metricTile(
    BuildContext context, {
    required String value,
    required String label,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _BalanceGauge extends StatelessWidget {
  const _BalanceGauge({
    required this.score,
    required this.label,
    required this.compact,
  });

  final int score;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final size = compact ? 118.0 : 134.0;
    final activeColor = score >= 75
        ? theme.colorScheme.primary
        : score >= 50
            ? theme.colorScheme.tertiary
            : theme.colorScheme.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.analyticsUnitBalanceScoreTitle,
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: size,
          height: size * 0.56,
          child: CustomPaint(
            painter: _SemiArcPainter(
              progress: score / 100,
              trackColor: theme.colorScheme.surfaceContainerHighest,
              activeColor: activeColor,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.analyticsScoreOutOf100(score),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: activeColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: activeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _SemiArcPainter extends CustomPainter {
  const _SemiArcPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 9.0;
    final radius = math.min(size.width / 2 - stroke, size.height - stroke);
    final center = Offset(size.width / 2, size.height - stroke / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SemiArcPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
