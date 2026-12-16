import 'dart:convert';

import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-configurable daily output group (preset) used to export multiple
/// separate rosters for a single day in one action (e.g., "Heybet" separate
/// from "Nöbet / Hazır Kıta / Gülüşkür / Heybet Akşam").
class DailyOutputGroup {
  const DailyOutputGroup({
    required this.id,
    required this.name,
    required this.todayKeywords,
    this.excludeKeywords = const [],
    this.includePreviousDayCarryover = false,
    this.enabled = true,
  });

  final String id;
  final String name;
  final List<String> todayKeywords;
  final List<String> excludeKeywords;
  final bool includePreviousDayCarryover;
  final bool enabled;

  DailyOutputGroup copyWith({
    String? id,
    String? name,
    List<String>? todayKeywords,
    List<String>? excludeKeywords,
    bool? includePreviousDayCarryover,
    bool? enabled,
  }) =>
      DailyOutputGroup(
        id: id ?? this.id,
        name: name ?? this.name,
        todayKeywords: todayKeywords ?? this.todayKeywords,
        excludeKeywords: excludeKeywords ?? this.excludeKeywords,
        includePreviousDayCarryover:
            includePreviousDayCarryover ?? this.includePreviousDayCarryover,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'todayKeywords': todayKeywords,
        'excludeKeywords': excludeKeywords,
        'includePreviousDayCarryover': includePreviousDayCarryover,
        'enabled': enabled,
      };

  static DailyOutputGroup? fromJson(Map<String, dynamic> map) {
    final id = (map['id'] as String?)?.trim() ?? '';
    final name = (map['name'] as String?)?.trim() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    final today = (map['todayKeywords'] as List<dynamic>? ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final exclude = (map['excludeKeywords'] as List<dynamic>? ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return DailyOutputGroup(
      id: id,
      name: name,
      todayKeywords: List.unmodifiable(today),
      excludeKeywords: List.unmodifiable(exclude),
      includePreviousDayCarryover:
          map['includePreviousDayCarryover'] as bool? ?? false,
      enabled: map['enabled'] as bool? ?? true,
    );
  }
}

class DailyOutputGroupPreferences {
  const DailyOutputGroupPreferences();

  static const _storageKey = 'daily_output_groups_v1';

  static final List<DailyOutputGroup> defaultGroups = List.unmodifiable([
    const DailyOutputGroup(
      id: 'heybet',
      name: 'Heybet',
      todayKeywords: ['HEYBET'],
      excludeKeywords: ['AKŞAM', 'GECE'],
      includePreviousDayCarryover: false,
      enabled: true,
    ),
    const DailyOutputGroup(
      id: 'nobet_diger',
      name: 'Nöbet-Hazır Kıta-Gülüşkür-Heybet Akşam',
      todayKeywords: [
        'NÖBET',
        'NÖBETÇİ',
        'HAZIR KITA',
        'GÜLÜŞKÜR',
        'HEYBET AKŞAM',
        'KULE',
      ],
      excludeKeywords: [],
      includePreviousDayCarryover: false,
      enabled: true,
    ),
  ]);

  Future<List<DailyOutputGroup>> loadGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return List<DailyOutputGroup>.from(defaultGroups);
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(DailyOutputGroup.fromJson)
          .whereType<DailyOutputGroup>()
          .toList();
      if (parsed.isEmpty) {
        return List<DailyOutputGroup>.from(defaultGroups);
      }
      return parsed;
    } catch (_) {
      return List<DailyOutputGroup>.from(defaultGroups);
    }
  }

  Future<void> saveGroups(List<DailyOutputGroup> groups) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode([for (final g in groups) g.toJson()]);
    await prefs.setString(_storageKey, payload);
  }

  Future<List<DailyOutputGroup>> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    return List<DailyOutputGroup>.from(defaultGroups);
  }

  /// Checks whether a card belongs to [group].
  /// Exclusion keywords always win so e.g. "Heybet Akşam" is never matched
  /// into the daytime "Heybet" group.
  static bool matchesCard({
    required String cardName,
    required Set<String> assignmentDuties,
    required DailyOutputGroup group,
  }) {
    final normCard = CarryoverDutyPreferences.normalize(cardName);
    final normDuties = assignmentDuties
        .map(CarryoverDutyPreferences.normalize)
        .where((d) => d.isNotEmpty)
        .toList();

    final normExcludes = group.excludeKeywords
        .map(CarryoverDutyPreferences.normalize)
        .where((k) => k.isNotEmpty)
        .toList();
    for (final ex in normExcludes) {
      if (normCard.contains(ex)) return false;
    }

    final normIncludes = group.todayKeywords
        .map(CarryoverDutyPreferences.normalize)
        .where((k) => k.isNotEmpty)
        .toList();
    if (normIncludes.isEmpty) return true;

    for (final inc in normIncludes) {
      if (normCard == inc || normCard.contains(inc)) return true;
      for (final duty in normDuties) {
        if (duty == inc || duty.contains(inc)) return true;
      }
    }
    return false;
  }

  /// Produces an Excel-safe sheet name (<= 31 chars, no forbidden symbols).
  static String sheetNameFor(String groupName) {
    final cleaned = groupName
        .replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'Liste';
    return cleaned.length <= 31 ? cleaned : cleaned.substring(0, 31).trim();
  }
}
