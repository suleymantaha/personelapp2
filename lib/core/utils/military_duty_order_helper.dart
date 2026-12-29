import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';

/// Duty category, guard-group classification, and official Nöbet Heyeti ordering.
class MilitaryDutyOrderHelper {
  const MilitaryDutyOrderHelper._();

  /// Returns primary roster category order:
  /// 10 (Nöbet Heyeti), 20 (Operasyonel), 30 (Hazır Kıta), 40 (Gülüşkür).
  static int getDutyCategoryOrder(String duty) {
    final upper = duty.toUpperCase().trim();
    if (isNobetciHeyetiDuty(duty)) return 10;
    if (upper.contains('HAZIR KITA') || upper.contains('HAZIRKITA')) return 30;
    if (upper.contains('GÜLÜŞKÜR') || upper.contains('GULUSKUR')) return 40;
    return 20;
  }

  /// Returns the official internal order of duties in the Nöbet Heyeti group.
  ///
  /// Unknown or legacy guard-duty labels are kept after the known duties while
  /// the export sorter applies rank, name and assignment id as stable
  /// tie-breakers.
  static int getNobetHeyetiDutyOrder(String duty) {
    final normalized = TurkishStringNormalizer.foldAscii(duty)
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), ' ')
        .trim();
    if (normalized.contains('HEYBET KOMUTANI')) return 10;
    if (normalized.contains('NOB SB') ||
        normalized.contains('NOBET SUBAY') ||
        normalized.contains('NOBETCI SUBAY')) {
      return 20;
    }
    if (normalized.contains('MEBS')) return 30;
    if (normalized.contains('GARAJ')) return 40;
    if (normalized.contains('TTZA')) return 50;
    if (normalized.contains('KULE')) return 60;
    return 999;
  }

  /// Returns text for the DİĞER (Görev/Açıklama) column based on duty category.
  static String getDigerCellText(String duty, {String? aciklama}) {
    final upper = duty.toUpperCase().trim();
    if (upper.contains('HAZIR KITA') || upper.contains('HAZIRKITA')) {
      return 'HAZIR KITA';
    }
    if (upper.contains('GÜLÜŞKÜR') || upper.contains('GULUSKUR')) {
      return 'GÜLÜŞKÜR';
    }
    if (isNobetciHeyetiDuty(duty)) {
      final explanation = aciklama?.trim() ?? '';
      return explanation.isNotEmpty ? explanation : duty.trim();
    }
    return '';
  }

  /// Returns the stable grouping code shared by PDF and Excel exporters.
  static String getRosterGroupCode(String duty) {
    final upper = duty.toUpperCase().trim();
    if (upper.contains('HAZIR KITA') || upper.contains('HAZIRKITA')) {
      return 'HAZIR_KITA';
    }
    if (upper.contains('GÜLÜŞKÜR') || upper.contains('GULUSKUR')) {
      return 'GULUSKUR';
    }
    if (isNobetciHeyetiDuty(duty)) {
      return 'NOBET_HEYETI';
    }
    return 'DIGER';
  }

  /// Checks if a duty string represents a guard duty (Nöbetçiler / Nöbetçi Heyeti).
  static bool isNobetciHeyetiDuty(String duty) {
    final d = duty.toUpperCase().trim();
    if (d.contains('HAZIR KITA') ||
        d.contains('GÜLÜŞKÜR') ||
        d.contains('GULUSKUR')) {
      return false;
    }
    return d.contains('NÖB') ||
        d.contains('NÖBET') ||
        d.contains('NOBET') ||
        d.contains('HEYBET KOMUTANI') ||
        d == 'KAZANCI';
  }
}
