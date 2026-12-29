import 'package:personelapp2/core/theme/badge_palette.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:material_ui/material_ui.dart';

/// Görev isimlerinin kısa kodlarını (Badge text) ve görsel renk temasını yöneten utility sınıfı.
class DutyAbbreviationMapper {
  static const _duties = {
    'METİ': (code: 'METİ', palette: BadgePalette.green),
    'HEYBET': (code: 'HEY', palette: BadgePalette.blue),
    'HEYBET KOMUTANI': (code: 'HEY', palette: BadgePalette.blue),
    'GÖREVLİ': (code: 'GÖR', palette: BadgePalette.green),
    'GARAJ NÖB.': (code: 'GAR', palette: BadgePalette.green),
    'MEBS NÖB.': (code: 'MEB', palette: BadgePalette.blue),
    'NÖB. SB.': (code: 'N.SB', palette: BadgePalette.red),
    'TTZA NÖB.': (code: 'TTZ', palette: BadgePalette.orange),
    'KULE NÖB.': (code: 'KUL', palette: BadgePalette.purple),
    'KAZANCI': (code: 'KZN', palette: BadgePalette.amber),
    'NÖBETÇİ': (code: 'Nbt', palette: BadgePalette.red),
    'GÜLÜŞKÜR': (code: 'Gş', palette: BadgePalette.sky),
    'HAZIR KITA': (code: 'H.K', palette: BadgePalette.orange),
    'NÖBET': (code: 'Nbt', palette: BadgePalette.red),
    'İZİNLİ': (code: 'İzn', palette: BadgePalette.neutral),
    'İSTİRAHATLİ': (code: 'İst', palette: BadgePalette.duty),
    'RAPORLU': (code: 'Rpr', palette: BadgePalette.amber),
    'SEVK': (code: 'Svk', palette: BadgePalette.purple),
  };

  /// Verilen görev adına göre kısa kodu getirir (Örn: "Gülüşkür" -> "Gş").
  static String getAbbreviation(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '';
    final upper = TurkishStringNormalizer.toUpperTr(trimmed);
    final duty = _duties[upper];
    if (duty != null) return duty.code;
    return trimmed.length > 3 ? trimmed.substring(0, 3) : trimmed;
  }

  static BadgePalette _palette(String name) =>
      _duties[TurkishStringNormalizer.toUpperTr(name.trim())]?.palette ??
      BadgePalette.neutral;

  static Color getBadgeBgColor(String fullName, {bool isDark = false}) {
    final palette = _palette(fullName);
    return isDark ? palette.darkBackground : palette.lightBackground;
  }

  static Color getTextColor(String fullName, {bool isDark = false}) {
    final palette = _palette(fullName);
    return isDark ? palette.darkText : palette.lightText;
  }
}
