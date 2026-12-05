import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

enum DashboardActionTone { primary, neutral }

class DashboardActionPalette {
  const DashboardActionPalette({
    required this.surface,
    required this.border,
    required this.iconSurface,
    required this.content,
    required this.surfaceGradient,
    required this.borderGradient,
    required this.iconGradient,
    required this.glowColor,
  });

  final Color surface;
  final Color border;
  final Color iconSurface;
  final Color content;
  final LinearGradient surfaceGradient;
  final LinearGradient borderGradient;
  final LinearGradient iconGradient;
  final Color glowColor;
}

extension DashboardActionTonePalette on DashboardActionTone {
  DashboardActionPalette resolve(BuildContext context) {
    final dark = context.isDarkMode;
    final accent = context.accentOrOlive;
    final alpha = this == DashboardActionTone.primary ? 0.14 : 0.08;

    final baseSurface = context.colorScheme.surface;
    final startColor = Color.alphaBlend(
      accent.withValues(alpha: dark ? 0.12 : 0.04),
      baseSurface,
    );
    final endColor = Color.alphaBlend(
      accent.withValues(alpha: dark ? 0.05 : 0.08),
      baseSurface,
    );

    final surfaceGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [startColor, endColor],
    );

    final borderGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.withValues(alpha: dark ? 0.75 : 0.65),
        accent.withValues(alpha: dark ? 0.35 : 0.30),
        dark
            ? VisualPalette.white.withValues(alpha: 0.25)
            : accent.withValues(alpha: 0.15),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final iconGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.withValues(alpha: dark ? 0.38 : 0.24),
        accent.withValues(alpha: dark ? 0.18 : 0.10),
      ],
    );

    return DashboardActionPalette(
      surface: accent.withValues(alpha: dark ? alpha + 0.04 : alpha),
      border: accent.withValues(
        alpha: this == DashboardActionTone.primary ? 0.85 : 0.32,
      ),
      iconSurface: accent.withValues(alpha: dark ? 0.22 : 0.10),
      content: accent,
      surfaceGradient: surfaceGradient,
      borderGradient: borderGradient,
      iconGradient: iconGradient,
      glowColor: accent,
    );
  }
}
