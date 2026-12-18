import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Calm dual-segment workload bar comparing per-person Team Deployments vs
/// Individual Guard/Watch duties against a shared vertical Unit Average line.
class TeamDualScaleBar extends StatelessWidget {
  const TeamDualScaleBar({
    super.key,
    required this.teamAvgX,
    required this.teamDeployShareRatio,
    required this.unitAverageX,
    required this.maxScaleAvgX,
    required this.teamDeployColor,
    required this.individualWatchColor,
  });

  final double teamAvgX;
  final double teamDeployShareRatio;
  final double unitAverageX;
  final double maxScaleAvgX;
  final Color teamDeployColor;
  final Color individualWatchColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safeMax = math.max(1.0, maxScaleAvgX);
    final totalRatio = (teamAvgX / safeMax).clamp(0.0, 1.0);
    final deployShare = teamDeployShareRatio.clamp(0.0, 1.0);
    final deployRatio = totalRatio * deployShare;
    final indivRatio = totalRatio * (1.0 - deployShare);
    final benchmarkRatio = (unitAverageX / safeMax).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final deployW = w * deployRatio;
        final indivW = w * indivRatio;
        final tickX =
            (w * benchmarkRatio).clamp(0.0, math.max(0.0, w - 2.0)).toDouble();

        return SizedBox(
          height: 12,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              if (totalRatio > 0)
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    width: deployW + indivW,
                    height: 8,
                    child: Row(
                      children: [
                        if (deployW > 0)
                          SizedBox(
                            width: deployW,
                            height: 8,
                            child: ColoredBox(color: teamDeployColor),
                          ),
                        if (indivW > 0)
                          SizedBox(
                            width: indivW,
                            height: 8,
                            child: ColoredBox(color: individualWatchColor),
                          ),
                      ],
                    ),
                  ),
                ),
              if (unitAverageX > 0)
                Positioned(
                  left: tickX,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
