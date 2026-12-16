import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user-customizable carryover (2-day) duty keywords for monthly
/// combined batch roster exports without altering existing database schemas.
class CarryoverDutyPreferences {
  const CarryoverDutyPreferences();

  static const _storageKey = 'monthly_batch_carryover_duties_v1';

  static final Set<String> defaultRules = Set.unmodifiable({
    ...DutyCoverage.twoDayDuties,
    'NÖBET',
    'NÖBETÇİ',
  });

  /// Duties that contain a generic carryover word (like "NÖBET") but do NOT
  /// actually carry over to the next day unless explicitly added by the user.
  static const Set<String> defaultExcludedKeywords = {
    'KULE',
  };

  static String normalize(String value) => value
      .trim()
      .toUpperCase()
      .replaceAll('İ', 'I')
      .replaceAll('I', 'I')
      .replaceAll('Ş', 'S')
      .replaceAll('Ğ', 'G')
      .replaceAll('Ü', 'U')
      .replaceAll('Ö', 'O')
      .replaceAll('Ç', 'C');

  Future<Set<String>> loadRules() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey);
    if (stored == null) return Set<String>.from(defaultRules);
    return stored.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
  }

  Future<void> saveRules(Set<String> rules) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = rules
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toList()
      ..sort();
    await prefs.setStringList(_storageKey, cleaned);
  }

  Future<Set<String>> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    return Set<String>.from(defaultRules);
  }

  /// Returns true if a card's title or any of its operational assignment duties
  /// matches one of the configured carryover rules.
  static bool matchesCard({
    required String cardName,
    required Set<String> assignmentDuties,
    required Set<String> rules,
  }) {
    if (rules.isEmpty) return false;
    final normalizedRules =
        rules.map(normalize).where((r) => r.isNotEmpty).toSet();
    if (normalizedRules.isEmpty) return false;

    bool isImplicitlyExcluded(String text) => defaultExcludedKeywords.any(
          (ex) =>
              text.contains(ex) &&
              !normalizedRules.any((rule) => rule.contains(ex)),
        );

    final normalizedCard = normalize(cardName);
    if (isImplicitlyExcluded(normalizedCard)) return false;

    if (normalizedRules.any((rule) =>
        normalizedCard == rule || normalizedCard.contains(rule))) {
      return true;
    }
    for (final duty in assignmentDuties) {
      final normDuty = normalize(duty);
      if (isImplicitlyExcluded(normDuty)) continue;
      if (normalizedRules.any(
        (rule) => normDuty == rule || normDuty.contains(rule),
      )) {
        return true;
      }
    }
    return false;
  }
}
