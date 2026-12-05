import 'package:material_ui/material_ui.dart';

/// Fixed illustration colors and categorical data colors shared by the UI.
abstract final class VisualPalette {
  static const transparent = Colors.transparent;
  static const white = Colors.white;
  static const black = Colors.black;
  static const flagLight = Color(0xFFD32F2F);
  static const flagDark = Color(0xFFE53935);

  static const chartLight = <Color>[
    Color(0xFF5048C8),
    Color(0xFF2563B8),
    Color(0xFF087D70),
    Color(0xFFA15B0A),
    Color(0xFF8847B6),
    Color(0xFFC03D4A),
    Color(0xFF536174),
  ];

  static const chartDark = <Color>[
    Color(0xFFA8A3FF),
    Color(0xFF89BAFF),
    Color(0xFF75D6C5),
    Color(0xFFF0BC73),
    Color(0xFFCFABF3),
    Color(0xFFFFA1AA),
    Color(0xFFB6C3D7),
  ];
}
