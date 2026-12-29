import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/app_backup_models.dart';
import 'package:personelapp2/core/services/app_backup_preferences.dart';
import 'package:personelapp2/core/services/task_team_repair_audit.dart';
import 'package:personelapp2/core/services/task_team_repair_sequences.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBackupCodec {
  const AppBackupCodec();

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  static const String format = 'nizam-full-backup';
  static const int backupVersion = 2;
  static const int maxBackupBytes = 50 * 1024 * 1024;
  static const int maxRecordsPerTable = 100000;

  static const preferenceKeys = AppBackupPreferences.preferenceKeys;

  static bool isCardOrderKey(String key) =>
      AppBackupPreferences.isCardOrderKey(key);

  static Set<String> savedPreferenceKeys(SharedPreferences prefs) =>
      AppBackupPreferences.savedPreferenceKeys(prefs);

  static Object? _canonicalize(Object? object) {
    if (object is Map) {
      final sortedKeys = object.keys.map((k) => k.toString()).toList()..sort();
      final sortedMap = <String, Object?>{};
      for (final key in sortedKeys) {
        sortedMap[key] = _canonicalize(object[key]);
      }
      return sortedMap;
    } else if (object is List) {
      return object.map(_canonicalize).toList();
    }
    return object;
  }

  static String computeCanonicalChecksum(Map<String, Object?> payload) {
    final canonical = _canonicalize(payload);
    final jsonStr = jsonEncode(canonical);
    return sha256.convert(utf8.encode(jsonStr)).toString();
  }

  static String computeLegacyChecksum(Map<String, Object?> payload) {
    return sha256.convert(utf8.encode(jsonEncode(payload))).toString();
  }

  Map<String, Object?> decode(String rawInput) {
    final input = _sanitizeInput(rawInput);
    if (utf8.encode(input).length > maxBackupBytes) {
      throw FormatException(_l10n.backupMaxSizeExceededError);
    }
    try {
      final decoded = jsonDecode(input);
      return expectObject(decoded, 'backup');
    } on FormatException {
      rethrow;
    } on Object {
      throw FormatException(_l10n.backupInvalidJsonError);
    }
  }

  ParsedAppBackup parseAndValidate(String input) =>
      parseAndValidateDecoded(decode(input));

  ParsedAppBackup parseAndValidateDecoded(Map<String, Object?> decoded) {
    if (decoded['format'] != format || decoded['version'] != backupVersion) {
      throw FormatException(_l10n.backupUnsupportedFormatError);
    }
    final payload = expectObject(decoded['payload'], 'payload');
    final expectedChecksum = _string(decoded['checksum'], 'checksum');
    final canonicalChecksum = computeCanonicalChecksum(payload);
    if (expectedChecksum != canonicalChecksum &&
        expectedChecksum != computeLegacyChecksum(payload)) {
      throw FormatException(_l10n.backupChecksumMismatchError);
    }

    TaskTeamRepairAudit.parse(payload['taskTeamRepairAudit']);
    final tables = expectObject(payload['tables'], 'tables');
    TaskTeamRepairSequences.parse(payload['sqliteSequences'], payload);
    final raw = _deserializeTables(tables);
    final preferences = AppBackupPreferences.sanitizeAndValidate(
      expectObject(payload['preferences'], 'preferences'),
    );
    final exportedAt = DateTime.tryParse(
      _string(decoded['exportedAt'], 'exportedAt'),
    );
    if (exportedAt == null) {
      throw FormatException(_l10n.backupInvalidDateError);
    }

    return _sanitizeAndBuildBackup(
      raw: raw,
      preferences: preferences,
      exportedAt: exportedAt,
    );
  }

  _RawBackupTables _deserializeTables(Map<String, Object?> tables) {
    return _RawBackupTables(
      users: _rows(tables, 'users', KullaniciTableData.fromJson),
      squads: _rows(tables, 'squads', TimTableData.fromJson),
      personnel: _rows(
        tables,
        'personnel',
        (json) => PersonelTableData.fromJson({
          'aktif': true,
          'isDemo': false,
          ...json,
        }),
      ),
      activities: _rows(
        tables,
        'activities',
        GunlukFaaliyetTableData.fromJson,
      ),
      assignments: _rows(
        tables,
        'assignments',
        FaaliyetPersonelAtamaTableData.fromJson,
      ),
      reports: _rows(tables, 'reports', RaporKayitTableData.fromJson),
      membershipHistory: _rows(
        tables,
        'membershipHistory',
        TimUyelikGecmisiTableData.fromJson,
      ),
      aliases: _rows(tables, 'aliases', PersonelIsimTakmaAdTableData.fromJson),
      bulkImportHistory: _rows(
        tables,
        'bulkImportHistory',
        TopluAktarimGecmisiTableData.fromJson,
      ),
    );
  }

  ParsedAppBackup _sanitizeAndBuildBackup({
    required _RawBackupTables raw,
    required Map<String, Object?> preferences,
    required DateTime exportedAt,
  }) {
    final userIds = raw.users.map((row) => row.id).toSet();
    final squadIds = raw.squads.map((row) => row.id).toSet();
    final personnelIds = raw.personnel.map((row) => row.id).toSet();
    final activityIds = raw.activities.map((row) => row.id).toSet();
    _requireUniqueIds('users', raw.users.map((row) => row.id));
    _requireUniqueIds('squads', raw.squads.map((row) => row.id));
    _requireUniqueIds('personnel', raw.personnel.map((row) => row.id));
    _requireUniqueIds('activities', raw.activities.map((row) => row.id));
    _requireUniqueIds('assignments', raw.assignments.map((row) => row.id));
    _requireUniqueIds('reports', raw.reports.map((row) => row.id));
    _requireUniqueIds(
      'membershipHistory',
      raw.membershipHistory.map((row) => row.id),
    );
    _requireUniqueIds('aliases', raw.aliases.map((row) => row.id));
    _requireUniqueIds(
      'bulkImportHistory',
      raw.bulkImportHistory.map((row) => row.id),
    );

    _requireReferences(
      raw.assignments.map((row) => row.faaliyetId),
      activityIds,
      _l10n.backupActivityAssignmentRefLabel,
    );
    _requireReferences(
      raw.assignments.map((row) => row.personelId),
      personnelIds,
      _l10n.backupPersonnelAssignmentRefLabel,
    );

    final users = raw.users
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();
    final squads = raw.squads
        .map((row) =>
            row.timKomutaniId != null && !userIds.contains(row.timKomutaniId!)
                ? row.copyWith(timKomutaniId: const Value(null))
                : row)
        .toList();
    final personnel = raw.personnel
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();
    final assignments = raw.assignments
        .map((row) =>
            row.gorevTimId != null && !squadIds.contains(row.gorevTimId!)
                ? row.copyWith(gorevTimId: const Value(null))
                : row)
        .toList();
    final reports = raw.reports
        .where((row) => personnelIds.contains(row.personelId))
        .toList();
    final aliases = raw.aliases
        .where((row) => personnelIds.contains(row.personelId))
        .toList();
    final membershipHistory = raw.membershipHistory
        .where((row) => personnelIds.contains(row.personelId))
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();

    return ParsedAppBackup(
      users: users,
      squads: squads,
      personnel: personnel,
      activities: raw.activities,
      assignments: assignments,
      reports: reports,
      membershipHistory: membershipHistory,
      aliases: aliases,
      bulkImportHistory: raw.bulkImportHistory,
      preferences: preferences,
      preview: AppBackupPreview(
        exportedAt: exportedAt,
        personnelCount: personnel.length,
        activityCount: raw.activities.length,
        assignmentCount: assignments.length,
        temgundrapDocumentCount:
            AppBackupPreferences.temgundrapDocumentCount(preferences),
      ),
    );
  }

  Map<String, Object?> expectObject(Object? value, String field) {
    if (value is! Map<Object?, Object?>) {
      throw FormatException(_l10n.backupInvalidFieldError(field));
    }
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  static String _sanitizeInput(String rawInput) {
    var cleaned = rawInput.trim();
    if (cleaned.startsWith('\uFEFF')) {
      cleaned = cleaned.substring(1).trim();
    }
    if (cleaned.startsWith('```')) {
      final lines = cleaned.split('\n');
      if (lines.length >= 2 &&
          lines.first.startsWith('```') &&
          lines.last.trim() == '```') {
        cleaned = lines.sublist(1, lines.length - 1).join('\n').trim();
      }
    }
    if (cleaned.startsWith('"') &&
        cleaned.endsWith('"') &&
        cleaned.length > 2) {
      try {
        final unescaped = jsonDecode(cleaned);
        if (unescaped is String) {
          cleaned = unescaped.trim();
        }
      } catch (_) {}
    }
    return cleaned;
  }

  String _string(Object? value, String field) {
    if (value is! String || value.isEmpty) {
      throw FormatException(_l10n.backupInvalidFieldError(field));
    }
    return value;
  }

  List<T> _rows<T>(
    Map<String, Object?> tables,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = tables[key];
    if (raw is! List<Object?> || raw.length > maxRecordsPerTable) {
      throw FormatException(_l10n.backupTableRecordsInvalidError(key));
    }
    try {
      return raw
          .map((item) =>
              fromJson(expectObject(item, key).cast<String, dynamic>()))
          .toList(growable: false);
    } on FormatException {
      rethrow;
    } on Object {
      throw FormatException(_l10n.backupTableRecordItemInvalidError(key));
    }
  }

  void _requireUniqueIds(String table, Iterable<int> ids) {
    final list = ids.toList();
    if (list.toSet().length != list.length) {
      throw FormatException(_l10n.backupDuplicateIdError(table));
    }
  }

  void _requireReferences(
    Iterable<int> references,
    Set<int> validIds,
    String label,
  ) {
    if (references.any((id) => !validIds.contains(id))) {
      throw FormatException(_l10n.backupMissingReferenceError(label));
    }
  }
}

class _RawBackupTables {
  const _RawBackupTables({
    required this.users,
    required this.squads,
    required this.personnel,
    required this.activities,
    required this.assignments,
    required this.reports,
    required this.membershipHistory,
    required this.aliases,
    required this.bulkImportHistory,
  });

  final List<KullaniciTableData> users;
  final List<TimTableData> squads;
  final List<PersonelTableData> personnel;
  final List<GunlukFaaliyetTableData> activities;
  final List<FaaliyetPersonelAtamaTableData> assignments;
  final List<RaporKayitTableData> reports;
  final List<TimUyelikGecmisiTableData> membershipHistory;
  final List<PersonelIsimTakmaAdTableData> aliases;
  final List<TopluAktarimGecmisiTableData> bulkImportHistory;
}
