import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';

/// Shared colors keep chart series, legends and details consistent in each mode.
abstract final class AnalyticsColors {
  static List<Color> series(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? VisualPalette.chartDark
          : VisualPalette.chartLight;

  static Color teamParticipation(BuildContext context) => series(context)[0];
  static Color days(BuildContext context) => series(context)[1];
}
