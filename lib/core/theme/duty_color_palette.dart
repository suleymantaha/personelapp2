import 'package:material_ui/material_ui.dart';

/// Single source of truth for duty colors across analytics ribbons,
/// monthly distribution bars, and matrix calendar tiles.
class DutyColorPalette {
  const DutyColorPalette._();

  static const _fallbackDark = <Color>[
    Color(0xFF38BDF8),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFFF472B6),
    Color(0xFFA78BFA),
    Color(0xFFFB7185),
    Color(0xFF2DD4BF),
    Color(0xFFFB923C),
    Color(0xFF818CF8),
    Color(0xFFA3E635),
    Color(0xFF22D3EE),
    Color(0xFFE879F9),
  ];

  static const _fallbackLight = <Color>[
    Color(0xFF0284C7),
    Color(0xFF059669),
    Color(0xFFD97706),
    Color(0xFFDB2777),
    Color(0xFF7C3AED),
    Color(0xFFE11D48),
    Color(0xFF0D9488),
    Color(0xFFEA580C),
    Color(0xFF4F46E5),
    Color(0xFF65A30D),
    Color(0xFF0891B2),
    Color(0xFFC026D3),
  ];

  /// Returns a stable, high-contrast color for any duty or leave type.
  /// Covers all built-in [DutyOrLeaveType.allDuties] plus common aliases,
  /// and deterministically maps any future/custom duty name.
  static Color colorFor(String duty, {required bool isDark}) {
    final u = _normalize(duty);

    // Non-operational statuses
    if (u.contains('IZIN')) {
      return isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    }
    if (u.contains('RAPOR')) {
      return isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    }
    if (u.contains('ISTIRAHAT')) {
      return isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    }
    if (u.contains('SEVK')) {
      return isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    }

    // Specific operational duties (ordered from most specific to general)
    if (u.contains('HEYBET KOMUTAN')) {
      return isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
    }
    if (u.contains('HEYBET AKSAM')) {
      return isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
    }
    if (u.contains('HEYBET')) {
      return isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    }
    if (u.contains('METI')) {
      return isDark ? const Color(0xFF65B32E) : const Color(0xFF4D8A1E);
    }
    if (u.contains('HAZIR KITA') || u.contains('HAZIRKITA')) {
      return isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
    }
    if (u.contains('GULUSKUR')) {
      return isDark ? const Color(0xFF06B6D4) : const Color(0xFF0891B2);
    }
    if (u.contains('MEBS')) {
      return isDark ? const Color(0xFFEC4899) : const Color(0xFFDB2777);
    }
    if (u.contains('GARAJ')) {
      return isDark ? const Color(0xFFF97316) : const Color(0xFFEA580C);
    }
    if (u.contains('TTZA')) {
      return isDark ? const Color(0xFFE11D48) : const Color(0xFFBE123C);
    }
    if (u.contains('KULE')) {
      return isDark ? const Color(0xFFC026D3) : const Color(0xFFA21CAF);
    }
    if (u.contains('NOB. SB') || u.contains('NOBETCI SUBAY')) {
      return isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
    }
    if (u.contains('KAZANCI')) {
      return isDark ? const Color(0xFFD97706) : const Color(0xFF92400E);
    }
    if (u.contains('DDE')) {
      return isDark ? const Color(0xFF14B8A6) : const Color(0xFF0D9488);
    }
    if (u.contains('EGITIM')) {
      return isDark ? const Color(0xFFA855F7) : const Color(0xFF9333EA);
    }
    if (u.contains('NOBETCI') || u.contains('NOB')) {
      return isDark ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED);
    }
    if (u.contains('GOREVLI')) {
      return isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
    }
    if (u == 'DIGER') {
      return isDark ? const Color(0xFF64748B) : const Color(0xFF475569);
    }

    // Deterministic fallback for any future/custom duty type
    final hash = u.codeUnits.fold<int>(17, (h, c) => (h * 31 + c) & 0x7FFFFFFF);
    final palette = isDark ? _fallbackDark : _fallbackLight;
    return palette[hash % palette.length];
  }

  static String _normalize(String value) => value
      .toUpperCase()
      .replaceAll('İ', 'I')
      .replaceAll('Ş', 'S')
      .replaceAll('Ğ', 'G')
      .replaceAll('Ü', 'U')
      .replaceAll('Ö', 'O')
      .replaceAll('Ç', 'C')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
