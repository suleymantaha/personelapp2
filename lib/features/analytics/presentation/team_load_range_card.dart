import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/x_day_summary.dart';

/// Displays each team's Min - Average - Max X range against the unit benchmark.
class TeamLoadRangeCard extends StatelessWidget {
  const TeamLoadRangeCard({super.key, required this.summary});

  final AnalyticsExecutiveSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.teams.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final globalMax = summary.teams
        .fold<int>(1, (m, t) => math.max(m, t.maxX));
    final unitAvg = summary.averageXPerPerson;

    return Card(
      key: const ValueKey('team-load-range-card'),
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  l10n.teamLoadRangeTitle,
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  l10n.teamLoadRangeUnitAvg(avgFmt.format(unitAvg)),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final team in summary.teams)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TeamRangeRow(
                  team: team,
                  globalMax: globalMax,
                  unitAvg: unitAvg,
                  avgFmt: avgFmt,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TeamRangeRow extends StatelessWidget {
  const _TeamRangeRow({
    required this.team,
    required this.globalMax,
    required this.unitAvg,
    required this.avgFmt,
  });

  final TeamXRow team;
  final int globalMax;
  final double unitAvg;
  final NumberFormat avgFmt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAboveAvg = team.averageXPerPerson > unitAvg * 1.15;
    final barColor =
        isAboveAvg ? theme.colorScheme.tertiary : theme.colorScheme.primary;
    final effPct = (team.effectiveRate * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                team.teamName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              context.l10n.teamLoadRangeRowStats(
                team.minX,
                team.maxX,
                avgFmt.format(team.averageXPerPerson),
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                context.l10n.analyticsEffectivePercentValue(effPct),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 16,
          child: CustomPaint(
            painter: _RangePainter(
              minRatio: team.minX / globalMax,
              avgRatio: team.averageXPerPerson / globalMax,
              maxRatio: team.maxX / globalMax,
              benchmarkRatio: unitAvg / globalMax,
              trackColor: theme.colorScheme.surfaceContainerHighest,
              rangeColor: barColor,
              benchmarkColor: theme.colorScheme.outline,
            ),
          ),
        ),
      ],
    );
  }
}

class _RangePainter extends CustomPainter {
  const _RangePainter({
    required this.minRatio,
    required this.avgRatio,
    required this.maxRatio,
    required this.benchmarkRatio,
    required this.trackColor,
    required this.rangeColor,
    required this.benchmarkColor,
  });

  final double minRatio;
  final double avgRatio;
  final double maxRatio;
  final double benchmarkRatio;
  final Color trackColor;
  final Color rangeColor;
  final Color benchmarkColor;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final usable = math.max(1.0, size.width - pad * 2);
    final cy = size.height / 2;
    double xOf(double ratio) => pad + usable * ratio.clamp(0.0, 1.0);

    // Base track
    canvas.drawLine(
      Offset(pad, cy),
      Offset(size.width - pad, cy),
      Paint()
        ..color = trackColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Unit average benchmark tick
    final bx = xOf(benchmarkRatio);
    canvas.drawLine(
      Offset(bx, 1),
      Offset(bx, size.height - 1),
      Paint()
        ..color = benchmarkColor
        ..strokeWidth = 1.5,
    );

    // Range bar (min to max)
    final minX = xOf(minRatio);
    final maxX = xOf(maxRatio);
    final avgX = xOf(avgRatio);
    canvas.drawLine(
      Offset(minX, cy),
      Offset(maxX, cy),
      Paint()
        ..color = rangeColor.withValues(alpha: 0.75)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Min and Max endpoints
    final dotPaint = Paint()..color = rangeColor;
    canvas.drawCircle(Offset(minX, cy), 3.5, dotPaint);
    canvas.drawCircle(Offset(maxX, cy), 3.5, dotPaint);

    // Average diamond marker
    final diamond = Path()
      ..moveTo(avgX, cy - 5.5)
      ..lineTo(avgX + 5.5, cy)
      ..lineTo(avgX, cy + 5.5)
      ..lineTo(avgX - 5.5, cy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = rangeColor);
  }

  @override
  bool shouldRepaint(covariant _RangePainter oldDelegate) =>
      oldDelegate.minRatio != minRatio ||
      oldDelegate.avgRatio != avgRatio ||
      oldDelegate.maxRatio != maxRatio ||
      oldDelegate.benchmarkRatio != benchmarkRatio ||
      oldDelegate.rangeColor != rangeColor;
}
