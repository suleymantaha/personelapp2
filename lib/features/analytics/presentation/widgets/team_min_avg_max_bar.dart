import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class TeamMinAvgMaxBar extends StatelessWidget {
  const TeamMinAvgMaxBar({
    super.key,
    required this.minRatio,
    required this.avgRatio,
    required this.maxRatio,
    required this.benchmarkRatio,
    required this.accentColor,
  });

  final double minRatio;
  final double avgRatio;
  final double maxRatio;
  final double benchmarkRatio;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 14,
      child: CustomPaint(
        painter: _MinAvgMaxPainter(
          minRatio: minRatio,
          avgRatio: avgRatio,
          maxRatio: maxRatio,
          benchmarkRatio: benchmarkRatio,
          trackColor: scheme.surfaceContainerHighest,
          rangeColor: accentColor,
          benchmarkColor: scheme.outline,
        ),
      ),
    );
  }
}

class _MinAvgMaxPainter extends CustomPainter {
  const _MinAvgMaxPainter({
    required this.minRatio,
    required this.avgRatio,
    required this.maxRatio,
    required this.benchmarkRatio,
    required this.trackColor,
    required this.rangeColor,
    required this.benchmarkColor,
  });

  final double minRatio, avgRatio, maxRatio, benchmarkRatio;
  final Color trackColor, rangeColor, benchmarkColor;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 5.0;
    final usable = math.max(1.0, size.width - pad * 2);
    final cy = size.height / 2;
    double xOf(double r) => pad + usable * r.clamp(0.0, 1.0);

    canvas.drawLine(
      Offset(pad, cy),
      Offset(size.width - pad, cy),
      Paint()
        ..color = trackColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final bx = xOf(benchmarkRatio);
    canvas.drawLine(
      Offset(bx, 1),
      Offset(bx, size.height - 1),
      Paint()
        ..color = benchmarkColor
        ..strokeWidth = 1.5,
    );
    final minX = xOf(minRatio);
    final maxX = xOf(maxRatio);
    final avgX = xOf(avgRatio);
    canvas.drawLine(
      Offset(minX, cy),
      Offset(maxX, cy),
      Paint()
        ..color = rangeColor.withValues(alpha: 0.78)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    final dot = Paint()..color = rangeColor;
    canvas.drawCircle(Offset(minX, cy), 3.2, dot);
    canvas.drawCircle(Offset(maxX, cy), 3.2, dot);
    final diamond = Path()
      ..moveTo(avgX, cy - 5)
      ..lineTo(avgX + 5, cy)
      ..lineTo(avgX, cy + 5)
      ..lineTo(avgX - 5, cy)
      ..close();
    canvas.drawPath(diamond, dot);
  }

  @override
  bool shouldRepaint(covariant _MinAvgMaxPainter old) =>
      old.minRatio != minRatio ||
      old.avgRatio != avgRatio ||
      old.maxRatio != maxRatio ||
      old.benchmarkRatio != benchmarkRatio ||
      old.rangeColor != rangeColor;
}
