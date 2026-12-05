import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_action_tone.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/tactical_hud_painter.dart';

class DashboardMenuCard extends StatelessWidget {
  const DashboardMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onTap,
    this.animationIndex = 0,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final DashboardActionTone tone;
  final VoidCallback onTap;
  final int animationIndex;

  @override
  Widget build(BuildContext context) {
    final palette = tone.resolve(context);
    final dark = context.isDarkMode;
    final compact = MediaQuery.sizeOf(context).height < 680;

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: palette.borderGradient,
            boxShadow: [
              BoxShadow(
                color: palette.glowColor.withValues(alpha: dark ? 0.24 : 0.14),
                blurRadius: 14,
                spreadRadius: -2,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color:
                    VisualPalette.black.withValues(alpha: dark ? 0.40 : 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(1.2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.8),
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: palette.surfaceGradient,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: TacticalHudPainter(
                      isDarkMode: dark,
                      accentColor: palette.content,
                    ),
                  ),
                ),
                // Glowing HUD Active Status Dot
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.content,
                      boxShadow: [
                        BoxShadow(
                          color: palette.content.withValues(
                            alpha: dark ? 0.90 : 0.70,
                          ),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                Material(
                  color: VisualPalette.transparent,
                  child: InkWell(
                    onTap: onTap,
                    splashColor: palette.content.withValues(alpha: 0.18),
                    highlightColor: palette.content.withValues(alpha: 0.09),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8.0 : 12.0,
                        vertical: compact ? 6.0 : 10.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              gradient: palette.iconGradient,
                              border: Border.all(
                                color: palette.content.withValues(
                                  alpha: dark ? 0.45 : 0.30,
                                ),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: palette.content.withValues(
                                    alpha: dark ? 0.35 : 0.20,
                                  ),
                                  blurRadius: 8,
                                  spreadRadius: -1,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(compact ? 5.0 : 7.0),
                              child: Icon(
                                icon,
                                size: compact ? 16 : 20,
                                color: palette.content,
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 2 : 4),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: compact ? 12 : 14,
                                        letterSpacing: 0.15,
                                        height: 1.15,
                                        shadows: dark
                                            ? [
                                                Shadow(
                                                  color: VisualPalette.black
                                                      .withValues(alpha: 0.6),
                                                  blurRadius: 3,
                                                  offset: const Offset(0, 1),
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: compact ? 9.5 : 11.0,
                                      letterSpacing: 0.1,
                                      color: context.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
