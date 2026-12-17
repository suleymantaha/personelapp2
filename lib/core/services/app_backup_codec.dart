import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/app_backup_models.dart';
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

  static const preferenceKeys = <String>{
    'temgundrap_documents_v1',
    'temgundrap_approver_defaults_v1',
    'bulk_import_keep_audit_text_enabled',
    'app_theme_mode',
    'roster_signers_v1',
  };

  static bool isCardOrderKey(String key) {
    const prefix = 'activity_card_order_';
    if (!key.startsWith(prefix)) return false;
    final date = key.substring(prefix.length);
    final parsed = DateTime.tryParse(date);
    return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) &&
        parsed != null &&
        parsed.toIso8601String().split('T').first == date;
  }

  static Set<String> savedPreferenceKeys(SharedPreferences prefs) => {
        ...preferenceKeys,
        ...prefs.getKeys().where(isCardOrderKey),
      };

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
    final rawUsers = _rows(tables, 'users', KullaniciTableData.fromJson);
    final rawSquads = _rows(tables, 'squads', TimTableData.fromJson);
    final rawPersonnel = _rows(
      tables,
      'personnel',
      (json) =>
          PersonelTableData.fromJson({'aktif': true, 'isDemo': false, ...json}),
    );
    final activities = _rows(
      tables,
      'activities',
      GunlukFaaliyetTableData.fromJson,
    );
    final rawAssignments = _rows(
      tables,
      'assignments',
      FaaliyetPersonelAtamaTableData.fromJson,
    );
    final rawReports = _rows(tables, 'reports', RaporKayitTableData.fromJson);
    final rawMembershipHistory = _rows(
      tables,
      'membershipHistory',
      TimUyelikGecmisiTableData.fromJson,
    );
    final rawAliases = _rows(
      tables,
      'aliases',
      PersonelIsimTakmaAdTableData.fromJson,
    );
    final bulkImportHistory = _rows(
      tables,
      'bulkImportHistory',
      TopluAktarimGecmisiTableData.fromJson,
    );
    final rawPreferences = expectObject(payload['preferences'], 'preferences');
    final preferences = _sanitizeAndValidatePreferences(rawPreferences);

    final userIds = rawUsers.map((row) => row.id).toSet();
    final squadIds = rawSquads.map((row) => row.id).toSet();
    final personnelIds = rawPersonnel.map((row) => row.id).toSet();
    final activityIds = activities.map((row) => row.id).toSet();
    _requireUniqueIds('users', rawUsers.map((row) => row.id));
    _requireUniqueIds('squads', rawSquads.map((row) => row.id));
    _requireUniqueIds('personnel', rawPersonnel.map((row) => row.id));
    _requireUniqueIds('activities', activities.map((row) => row.id));
    _requireUniqueIds('assignments', rawAssignments.map((row) => row.id));
    _requireUniqueIds('reports', rawReports.map((row) => row.id));
    _requireUniqueIds(
      'membershipHistory',
      rawMembershipHistory.map((row) => row.id),
    );
    _requireUniqueIds('aliases', rawAliases.map((row) => row.id));
    _requireUniqueIds(
      'bulkImportHistory',
      bulkImportHistory.map((row) => row.id),
    );

    _requireReferences(
      rawAssignments.map((row) => row.faaliyetId),
      activityIds,
      _l10n.backupActivityAssignmentRefLabel,
    );
    _requireReferences(
      rawAssignments.map((row) => row.personelId),
      personnelIds,
      _l10n.backupPersonnelAssignmentRefLabel,
    );

    final users = rawUsers
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();
    final squads = rawSquads
        .map((row) =>
            row.timKomutaniId != null && !userIds.contains(row.timKomutaniId!)
                ? row.copyWith(timKomutaniId: const Value(null))
                : row)
        .toList();
    final personnel = rawPersonnel
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();
    final assignments = rawAssignments
        .map((row) =>
            row.gorevTimId != null && !squadIds.contains(row.gorevTimId!)
                ? row.copyWith(gorevTimId: const Value(null))
                : row)
        .toList();
    final reports = rawReports
        .where((row) => personnelIds.contains(row.personelId))
        .toList();
    final aliases = rawAliases
        .where((row) => personnelIds.contains(row.personelId))
        .toList();
    final membershipHistory = rawMembershipHistory
        .where((row) => personnelIds.contains(row.personelId))
        .map((row) => row.timId != null && !squadIds.contains(row.timId!)
            ? row.copyWith(timId: const Value(null))
            : row)
        .toList();

    final exportedAt = DateTime.tryParse(
      _string(decoded['exportedAt'], 'exportedAt'),
    );
    if (exportedAt == null) {
      throw FormatException(_l10n.backupInvalidDateError);
    }
    return ParsedAppBackup(
      users: users,
      squads: squads,
      personnel: personnel,
      activities: activities,
      assignments: assignments,
      reports: reports,
      membershipHistory: membershipHistory,
      aliases: aliases,
      bulkImportHistory: bulkImportHistory,
      preferences: preferences,
      preview: AppBackupPreview(
        exportedAt: exportedAt,
        personnelCount: personnel.length,
        activityCount: activities.length,
        assignmentCount: assignments.length,
        temgundrapDocumentCount: _temgundrapCount(preferences),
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

  Map<String, Object?> _sanitizeAndValidatePreferences(
    Map<String, Object?> preferences,
  ) {
    final sanitized = <String, Object?>{
      for (final entry in preferences.entries)
        if (preferenceKeys.contains(entry.key) || isCardOrderKey(entry.key))
          entry.key: entry.value,
    };
    _validatePreferences(sanitized);
    return sanitized;
  }

  void _validatePreferences(Map<String, Object?> preferences) {
    for (final entry in preferences.entries) {
      final valid = entry.value is bool ||
          entry.value is int ||
          entry.value is double ||
          entry.value is String ||
          (entry.value is List<Object?> &&
              (entry.value as List<Object?>).every((item) => item is String));
      if (!valid) {
        throw FormatException(_l10n.backupPreferenceInvalidError(entry.key));
      }
    }
    final signers = preferences['roster_signers_v1'];
    if (signers != null) {
      try {
        final rows = jsonDecode(signers as String) as List;
        if (rows.length != 2 ||
            rows.any((row) =>
                row is! Map ||
                row['name'] is! String ||
                row['rank'] is! String ||
                row['role'] is! String)) {
          throw const FormatException();
        }
      } catch (_) {
        throw FormatException(_l10n.backupInvalidRosterSignersError);
      }
    }
    final defaults = preferences['temgundrap_approver_defaults_v1'];
    if (defaults != null) {
      try {
        final decoded = jsonDecode(defaults as String) as Map<String, dynamic>;
        if (decoded.values.any((value) => value is! String)) {
          throw const FormatException();
        }
      } catch (_) {
        throw FormatException(_l10n.backupInvalidApproverDefaultsError);
      }
    }
    for (final entry in preferences.entries.where(
      (entry) => isCardOrderKey(entry.key),
    )) {
      final value = entry.value;
      if (value is! List<Object?> ||
          value.any((id) => id is! String || int.tryParse(id) == null)) {
        throw FormatException(_l10n.backupInvalidCardOrderError);
      }
    }
    _temgundrapCount(preferences);
  }

  int _temgundrapCount(Map<String, Object?> preferences) {
    final raw = preferences['temgundrap_documents_v1'];
    if (raw == null) return 0;
    if (raw is! String) {
      throw FormatException(_l10n.backupInvalidTemgundrapError);
    }
    try {
      final documents = jsonDecode(raw);
      if (documents is! List<Object?>) {
        throw FormatException(_l10n.backupInvalidTemgundrapError);
      }
      return documents.length;
    } on FormatException {
      rethrow;
    } on Object {
      throw FormatException(_l10n.backupInvalidTemgundrapError);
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
