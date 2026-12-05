import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

double contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  for (final colors in [AppCustomColors.light, AppCustomColors.dark]) {
    test(
      'warning text remains readable on its status background ($colors)',
      () {
        expect(
          contrastRatio(colors.statusPendingText, colors.statusPendingBg),
          greaterThanOrEqualTo(4.5),
        );
      },
    );
  }
  for (final theme in [AppTheme.militaryTheme, AppTheme.darkMilitaryTheme]) {
    test(
        'interactive and header foregrounds remain readable (${theme.brightness})',
        () {
      final scheme = theme.colorScheme;
      final custom = theme.extension<AppCustomColors>()!;
      for (final pair in [
        (scheme.onPrimary, scheme.primary),
        (scheme.onSecondary, scheme.secondary),
        (scheme.onSurfaceVariant, scheme.surface),
        (custom.onAccentOrOlive, custom.accentOrOlive),
        (custom.squadBadgeText, custom.squadBadgeBg),
        (const Color(0xFFFFFFFF), custom.headerBg),
        (const Color(0xFFFFFFFF), custom.headerBgSecondary),
      ]) {
        expect(contrastRatio(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
      }
    });
  }
  test('light theme uses the graphite and iris palette', () {
    final theme = AppTheme.militaryTheme;

    expect(theme.colorScheme.primary, const Color(0xFF5048C8));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF5F6FB));
    expect(theme.colorScheme.onSurface, const Color(0xFF202331));
    expect(
      contrastRatio(theme.colorScheme.onSurface, theme.colorScheme.surface),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('dark theme uses graphite surfaces and a light iris accent', () {
    final theme = AppTheme.darkMilitaryTheme;

    expect(theme.colorScheme.primary, const Color(0xFFA8A3FF));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF101218));
    expect(theme.colorScheme.surface, const Color(0xFF1B1E28));
    expect(
      contrastRatio(theme.colorScheme.onSurface, theme.colorScheme.surface),
      greaterThanOrEqualTo(4.5),
    );
  });
}
