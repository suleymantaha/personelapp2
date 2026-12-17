import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';

/// Refined single crimson Turkish crescent-and-star emblem badge for AppBar.
class DashboardBrandEmblem extends StatelessWidget {
  const DashboardBrandEmblem({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const _BrandEmblemPainter()),
    );
  }
}

class _BrandEmblemPainter extends CustomPainter {
  const _BrandEmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.28));
    canvas.drawRRect(rrect, Paint()..color = VisualPalette.flagLight);

    final cx = size.width * 0.45;
    final cy = size.height * 0.50;
    final outerR = size.width * 0.23;

    final outer = Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: outerR));
    final inner = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(cx + outerR * 0.28, cy),
        radius: outerR * 0.79,
      ));
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(crescent, Paint()..color = VisualPalette.white);

    final starCenter = Offset(cx + outerR * 1.15, cy);
    final starPath = Path();
    final starR = outerR * 0.44;
    final starInnerR = starR * 0.39;
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? starR : starInnerR;
      final angle = (i * math.pi / 5) - (math.pi / 2);
      final x = starCenter.dx + r * math.cos(angle);
      final y = starCenter.dy + r * math.sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = VisualPalette.white);
  }

  @override
  bool shouldRepaint(covariant _BrandEmblemPainter oldDelegate) => false;
}

class DashboardBrandHeader extends StatelessWidget {
  const DashboardBrandHeader({
    required this.date,
    required this.isAdmin,
    required this.isBackupRecent,
    required this.onBackupTap,
    required this.onSettingsTap,
    super.key,
  });

  final DateTime date;
  final bool isAdmin;
  final bool isBackupRecent;
  final VoidCallback onBackupTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final l10n = context.l10n;
    final dateStr = DateFormat('d MMM E', 'tr_TR').format(date);
    final roleStr = isAdmin
        ? l10n.dashboardRoleAdminShort
        : l10n.dashboardRoleCommanderShort;
    final backupColor = isBackupRecent ? context.approvedColor : context.pendingColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!dark)
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  VisualPalette.flagLight,
                  VisualPalette.flagDark,
                  AppColors.primaryLight,
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
          child: Row(
            children: [
              const DashboardBrandEmblem(size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.appTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        height: 1.1,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '$dateStr · $roleStr',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isAdmin) ...[
                Material(
                  color: backupColor.withValues(alpha: dark ? 0.14 : 0.10),
                  shape: StadiumBorder(
                    side: BorderSide(color: backupColor.withValues(alpha: 0.36)),
                  ),
                  child: InkWell(
                    key: const ValueKey('dashboard-backup-pill'),
                    customBorder: const StadiumBorder(),
                    onTap: onBackupTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: backupColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isBackupRecent
                                ? l10n.dashboardBackupCurrent
                                : l10n.dashboardBackupNeeded,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: backupColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              IconButton(
                key: const ValueKey('dashboard-settings-button'),
                icon: const Icon(Icons.settings_outlined),
                tooltip: l10n.settingsTitle,
                onPressed: onSettingsTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
