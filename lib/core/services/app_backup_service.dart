import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show ComputeCallback, compute;
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/app_backup_codec.dart';
import 'package:personelapp2/core/services/app_backup_models.dart';
import 'package:personelapp2/core/services/task_team_repair_audit.dart';
import 'package:personelapp2/core/services/task_team_repair_sequences.dart';
import 'package:personelapp2/features/personnel/services/personnel_backup_service.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:personelapp2/core/services/app_backup_models.dart';

class AppBackupService {
  AppBackupService(this.db, {Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final AppDatabase db;
  final Future<SharedPreferences> Function() _preferences;
  final AppBackupCodec _codec = const AppBackupCodec();

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  static const String lastBackupIsoPrefKey = 'nizam_last_backup_iso';
  static const String format = AppBackupCodec.format;
  static const int backupVersion = AppBackupCodec.backupVersion;
  static const int maxBackupBytes = AppBackupCodec.maxBackupBytes;
  static const int maxRecordsPerTable = AppBackupCodec.maxRecordsPerTable;
  static const int isolateThresholdChars = 32 * 1024;

  static Future<R> _runPayloadTask<R>(
    ComputeCallback<String, R> callback,
    String payload,
  ) async {
    if (payload.length < isolateThresholdChars) {
      return callback(payload);
    }
    return compute(callback, payload);
  }

  static String computeCanonicalChecksum(Map<String, Object?> payload) =>
      AppBackupCodec.computeCanonicalChecksum(payload);

  static String computeLegacyChecksum(Map<String, Object?> payload) =>
      AppBackupCodec.computeLegacyChecksum(payload);

  Future<String> exportBackupJson() async {
    final prefs = await _preferences();
    final encoded = await db.transaction(() => _exportSnapshot(prefs));
    await prefs.setString(lastBackupIsoPrefKey, DateTime.now().toIso8601String());
    return encoded;
  }

  Future<String> _exportSnapshot(SharedPreferences prefs) async {
    final usersList = await db.select(db.kullaniciTable).get();
    final squadsList = await db.select(db.timTable).get();
    final personnelList = await db.select(db.personelTable).get();
    final userIds = usersList.map((r) => r.id).toSet();
    final squadIds = squadsList.map((r) => r.id).toSet();
    final personnelIds = personnelList.map((r) => r.id).toSet();

    final payload = <String, Object?>{
      'databaseSchemaVersion': db.schemaVersion,
      'tables': <String, Object?>{
        'users': usersList
            .map((row) => row.timId != null && !squadIds.contains(row.timId!)
                ? row.copyWith(timId: const Value(null))
                : row)
            .map((row) => row.toJson())
            .toList(),
        'squads': squadsList
            .map((row) => row.timKomutaniId != null &&
                    !userIds.contains(row.timKomutaniId!)
                ? row.copyWith(timKomutaniId: const Value(null))
                : row)
            .map((row) => row.toJson())
            .toList(),
        'personnel': personnelList
            .map((row) => row.timId != null && !squadIds.contains(row.timId!)
                ? row.copyWith(timId: const Value(null))
                : row)
            .map((row) => row.toJson())
            .toList(),
        'activities': (await db.select(db.gunlukFaaliyetTable).get())
            .map((row) => row.toJson())
            .toList(),
        'assignments': (await db.select(db.faaliyetPersonelAtamaTable).get())
            .where((row) => personnelIds.contains(row.personelId))
            .map((row) =>
                row.gorevTimId != null && !squadIds.contains(row.gorevTimId!)
                    ? row.copyWith(gorevTimId: const Value(null))
                    : row)
            .map((row) => row.toJson())
            .toList(),
        'reports': (await db.select(db.raporKayitTable).get())
            .where((row) => personnelIds.contains(row.personelId))
            .map((row) => row.toJson())
            .toList(),
        'membershipHistory': (await db.select(db.timUyelikGecmisiTable).get())
            .where((row) => personnelIds.contains(row.personelId))
            .map((row) => row.timId != null && !squadIds.contains(row.timId!)
                ? row.copyWith(timId: const Value(null))
                : row)
            .map((row) => row.toJson())
            .toList(),
        'aliases': (await db.select(db.personelIsimTakmaAdTable).get())
            .where((row) => personnelIds.contains(row.personelId))
            .map((row) => row.toJson())
            .toList(),
        'bulkImportHistory':
            (await db.select(db.topluAktarimGecmisiTable).get())
                .map((row) => row.toJson())
                .toList(),
      },
      'taskTeamRepairAudit': await TaskTeamRepairAudit.read(db),
      'sqliteSequences': await TaskTeamRepairSequences.read(db),
      'preferences': <String, Object?>{
        for (final key in AppBackupCodec.savedPreferenceKeys(prefs))
          if (prefs.containsKey(key)) key: prefs.get(key),
      },
    };
    final envelope = <String, Object?>{
      'format': format,
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'checksum': computeCanonicalChecksum(payload),
      'payload': payload,
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// Repair requires a backup whose restore representation loses no values.
  void verifyLosslessBackupJson(String jsonString) {
    final decoded = _codec.decode(jsonString);
    final payload = _codec.expectObject(decoded['payload'], 'payload');
    final data = _codec.parseAndValidate(jsonString);
    final restored = <String, Object?>{
      'databaseSchemaVersion': payload['databaseSchemaVersion'],
      'tables': <String, Object?>{
        'users': data.users.map((r) => r.toJson()).toList(),
        'squads': data.squads.map((r) => r.toJson()).toList(),
        'personnel': data.personnel.map((r) => r.toJson()).toList(),
        'activities': data.activities.map((r) => r.toJson()).toList(),
        'assignments': data.assignments.map((r) => r.toJson()).toList(),
        'reports': data.reports.map((r) => r.toJson()).toList(),
        'membershipHistory':
            data.membershipHistory.map((r) => r.toJson()).toList(),
        'aliases': data.aliases.map((r) => r.toJson()).toList(),
        'bulkImportHistory':
            data.bulkImportHistory.map((r) => r.toJson()).toList(),
      },
      'taskTeamRepairAudit':
          TaskTeamRepairAudit.parse(payload['taskTeamRepairAudit']),
      'preferences': data.preferences,
      'sqliteSequences':
          TaskTeamRepairSequences.parse(payload['sqliteSequences'], payload),
    };
    if (computeCanonicalChecksum(restored) !=
        computeCanonicalChecksum(payload)) {
      throw StateError(_l10n.backupLosslessVerificationError);
    }
  }

  Future<AppBackupPreview> inspectBackupJson(String jsonString) =>
      _runPayloadTask(_inspectBackupInIsolate, jsonString);

  Future<AppBackupRestoreResult> restoreBackupJson(String jsonString) async {
    final prepared = await _runPayloadTask(
      _prepareRestoreInIsolate,
      jsonString,
    );
    if (prepared.legacy) {
      final count = await PersonnelBackupService(
        db,
      ).importBackupJson(jsonString);
      await _recordLastBackupTimestampBestEffort();
      return AppBackupRestoreResult(legacy: true, importedPersonnel: count);
    }

    final parsed = prepared.parsed!;
    final audit = prepared.audit!;
    final sequences = prepared.sequences!;
    final prefs = await _preferences();
    final oldPreferences = <String, Object?>{
      for (final key in AppBackupCodec.savedPreferenceKeys(prefs))
        if (prefs.containsKey(key)) key: prefs.get(key),
    };

    try {
      await _replacePreferences(prefs, parsed.preferences);
      await db.transaction(() async {
        await _replaceDatabase(parsed);
        await TaskTeamRepairAudit.replace(db, audit);
        await TaskTeamRepairSequences.restore(db, sequences, audit);
      });
    } on Object {
      try {
        await _replacePreferences(prefs, oldPreferences);
      } on Object {
        // Preserve the original restore failure instead of masking it.
      }
      rethrow;
    }

    await prefs.setString(
      lastBackupIsoPrefKey,
      DateTime.now().toIso8601String(),
    );
    return AppBackupRestoreResult(
      legacy: false,
      importedPersonnel: parsed.personnel.length,
      importedActivities: parsed.activities.length,
      importedTemgundrapDocuments: parsed.preview.temgundrapDocumentCount,
    );
  }

  Future<void> _replaceDatabase(ParsedAppBackup data) async {
    await db.delete(db.faaliyetPersonelAtamaTable).go();
    await db.delete(db.raporKayitTable).go();
    await db.delete(db.personelIsimTakmaAdTable).go();
    await db.delete(db.timUyelikGecmisiTable).go();
    await db.delete(db.gunlukFaaliyetTable).go();
    await db.delete(db.topluAktarimGecmisiTable).go();
    await db.delete(db.personelTable).go();
    await db
        .update(db.kullaniciTable)
        .write(const KullaniciTableCompanion(timId: Value(null)));
    await db
        .update(db.timTable)
        .write(const TimTableCompanion(timKomutaniId: Value(null)));
    await db.delete(db.timTable).go();
    await db.delete(db.kullaniciTable).go();

    for (final row in data.users) {
      await db
          .into(db.kullaniciTable)
          .insert(row.copyWith(timId: const Value(null)));
    }
    for (final row in data.squads) {
      await db
          .into(db.timTable)
          .insert(row.copyWith(timKomutaniId: const Value(null)));
    }
    for (final row in data.users.where((row) => row.timId != null)) {
      await (db.update(db.kullaniciTable)
            ..where((table) => table.id.equals(row.id)))
          .write(KullaniciTableCompanion(timId: Value(row.timId)));
    }
    for (final row in data.squads.where((row) => row.timKomutaniId != null)) {
      await (db.update(db.timTable)..where((table) => table.id.equals(row.id)))
          .write(TimTableCompanion(timKomutaniId: Value(row.timKomutaniId)));
    }
    await db.batch((batch) {
      batch.insertAll(db.personelTable, data.personnel);
      batch.insertAll(db.gunlukFaaliyetTable, data.activities);
      batch.insertAll(db.faaliyetPersonelAtamaTable, data.assignments);
      batch.insertAll(db.raporKayitTable, data.reports);
      batch.insertAll(db.timUyelikGecmisiTable, data.membershipHistory);
      batch.insertAll(db.personelIsimTakmaAdTable, data.aliases);
      batch.insertAll(db.topluAktarimGecmisiTable, data.bulkImportHistory);
    });
  }

  Future<void> _replacePreferences(
    SharedPreferences prefs,
    Map<String, Object?> values,
  ) async {
    for (final key in {
      ...AppBackupCodec.savedPreferenceKeys(prefs),
      ...values.keys,
    }) {
      if (prefs.containsKey(key) && !await prefs.remove(key)) {
        throw StateError(_l10n.backupPreferenceClearError(key));
      }
    }
    for (final entry in values.entries) {
      final value = entry.value;
      final saved = switch (value) {
        final bool v => prefs.setBool(entry.key, v),
        final int v => prefs.setInt(entry.key, v),
        final double v => prefs.setDouble(entry.key, v),
        final String v => prefs.setString(entry.key, v),
        final List<Object?> v => prefs.setStringList(
            entry.key,
            v.map((item) => item as String).toList(),
          ),
        _ => throw FormatException(_l10n.backupPreferenceInvalidError(entry.key)),
      };
      if (!await saved) {
        throw StateError(_l10n.backupPreferenceSaveError(entry.key));
      }
    }
  }

  Future<void> _recordLastBackupTimestampBestEffort() async {
    try {
      final prefs = await _preferences();
      await prefs.setString(
        lastBackupIsoPrefKey,
        DateTime.now().toIso8601String(),
      );
    } on Object {
      // Legacy v1 restore imports DB records only; ignore unavailable
      // preference storage (e.g., headless tests without binding).
    }
  }
}

AppBackupPreview _inspectBackupInIsolate(String jsonString) {
  const codec = AppBackupCodec();
  final decoded = codec.decode(jsonString);
  if (decoded['format'] != AppBackupCodec.format && decoded['version'] == 1) {
    final personnel = decoded['personnel'];
    final exportedAt = DateTime.tryParse(
      decoded['exportedAt']?.toString() ?? '',
    );
    return AppBackupPreview(
      exportedAt: exportedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      personnelCount: personnel is List<Object?> ? personnel.length : 0,
      activityCount: 0,
      assignmentCount: 0,
      temgundrapDocumentCount: 0,
      legacy: true,
    );
  }
  return codec.parseAndValidateDecoded(decoded).preview;
}

class _PreparedRestore {
  const _PreparedRestore({
    required this.legacy,
    this.parsed,
    this.audit,
    this.sequences,
  });

  final bool legacy;
  final ParsedAppBackup? parsed;
  final List<Map<String, Object?>>? audit;
  final Map<String, int>? sequences;
}

_PreparedRestore _prepareRestoreInIsolate(String jsonString) {
  const codec = AppBackupCodec();
  final decoded = codec.decode(jsonString);
  if (decoded['format'] != AppBackupCodec.format && decoded['version'] == 1) {
    return const _PreparedRestore(legacy: true);
  }
  final parsed = codec.parseAndValidateDecoded(decoded);
  final payload = codec.expectObject(decoded['payload'], 'payload');
  return _PreparedRestore(
    legacy: false,
    parsed: parsed,
    audit: TaskTeamRepairAudit.parse(payload['taskTeamRepairAudit']),
    sequences: TaskTeamRepairSequences.parse(
      payload['sqliteSequences'],
      payload,
    ),
  );
}
