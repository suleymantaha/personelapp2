import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'app_colors.dart';
import 'app_custom_colors.dart';

export 'app_colors.dart';
export 'app_custom_colors.dart';
export 'theme_context.dart';

class AppTheme {
  static ThemeData get militaryTheme => _build(Brightness.light);

  static ThemeData get darkMilitaryTheme => _build(Brightness.dark);

  static ColorScheme _buildColorScheme({
    required Brightness brightness,
    required bool dark,
    required Color surface,
    required AppCustomColors custom,
  }) {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primaryLight,
      brightness: brightness,
      primary: dark ? AppColors.primaryDark : AppColors.primaryLight,
      onPrimary: dark ? AppColors.onPrimaryDark : AppColors.white,
      primaryContainer: dark ? AppColors.selectedDark : AppColors.selectedLight,
      onPrimaryContainer: dark ? AppColors.primaryDark : AppColors.primaryLight,
      secondary: dark ? AppColors.secondaryDark : AppColors.secondaryLight,
      onSecondary: dark ? AppColors.onSecondaryDark : AppColors.white,
      secondaryContainer:
          dark ? AppColors.selectedDark : AppColors.selectedLight,
      onSecondaryContainer:
          dark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      surface: surface,
      onSurface: dark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      surfaceContainerLow:
          dark ? AppColors.surfaceContainerLowDark : AppColors.backgroundLight,
      surfaceContainer: surface,
      surfaceContainerHigh: dark
          ? AppColors.surfaceContainerHighDark
          : AppColors.backgroundSecondaryLight,
      surfaceContainerHighest: dark
          ? AppColors.surfaceContainerHighestDark
          : AppColors.backgroundSecondaryLight,
      onSurfaceVariant:
          dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      outlineVariant: custom.cardBorderColor,
      shadow: custom.shadowColor,
      surfaceTint: AppColors.transparent,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final custom = dark ? AppCustomColors.dark : AppCustomColors.light;
    final background =
        dark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surface = dark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final scheme = _buildColorScheme(
      brightness: brightness,
      dark: dark,
      surface: surface,
      custom: custom,
    );
    final radius = BorderRadius.circular(AppSpacing.cardRadius);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: custom.cardBorderColor),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      dividerColor: custom.cardBorderColor,
      colorScheme: scheme,
      extensions: [custom],
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        shadowColor: custom.shadowColor,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: custom.cardBorderColor),
          borderRadius: radius,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: custom.cardBorderColor),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: AppColors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.primaryContainer,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.surfaceContainerLowDark : surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
    );
  }
}
