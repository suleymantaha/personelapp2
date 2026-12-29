import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class AppBackupPreferences {
  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  static const preferenceKeys = <String>{
    'temgundrap_documents_v1',
    'temgundrap_approver_defaults_v1',
    'temgundrap_catalog_v1',
    'temgundrap_description_templates_v1',
    'bulk_import_keep_audit_text_enabled',
    'app_theme_mode',
    'roster_signers_v1',
    'monthly_batch_carryover_duties_v1',
    'daily_output_groups_v1',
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

  static Map<String, Object?> sanitizeAndValidate(
    Map<String, Object?> preferences,
  ) {
    final sanitized = <String, Object?>{
      for (final entry in preferences.entries)
        if (preferenceKeys.contains(entry.key) || isCardOrderKey(entry.key))
          entry.key: entry.value,
    };
    _validateTypes(sanitized);
    _validateRosterSigners(sanitized['roster_signers_v1']);
    _validateApproverDefaults(sanitized['temgundrap_approver_defaults_v1']);
    _validateCarryoverDuties(sanitized['monthly_batch_carryover_duties_v1']);
    _validateDailyOutputGroups(sanitized['daily_output_groups_v1']);
    _validateTemgundrapCatalog(sanitized['temgundrap_catalog_v1']);
    _validateDescriptionTemplates(
      sanitized['temgundrap_description_templates_v1'],
    );
    _validateCardOrders(sanitized);
    temgundrapDocumentCount(sanitized);
    return sanitized;
  }

  static int temgundrapDocumentCount(Map<String, Object?> preferences) {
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

  static void _validateTypes(Map<String, Object?> preferences) {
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
  }

  static void _validateRosterSigners(Object? signers) {
    if (signers == null) return;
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

  static void _validateApproverDefaults(Object? defaults) {
    if (defaults == null) return;
    try {
      final decoded = jsonDecode(defaults as String) as Map<String, dynamic>;
      if (decoded.values.any((value) => value is! String)) {
        throw const FormatException();
      }
    } catch (_) {
      throw FormatException(_l10n.backupInvalidApproverDefaultsError);
    }
  }

  static void _validateCarryoverDuties(Object? value) {
    if (value == null) return;
    if (value is! List<Object?> || value.any((item) => item is! String)) {
      throw FormatException(
        _l10n.backupPreferenceInvalidError('monthly_batch_carryover_duties_v1'),
      );
    }
  }

  static void _validateDailyOutputGroups(Object? value) {
    if (value == null) return;
    try {
      final decoded = jsonDecode(value as String);
      if (decoded is! List<Object?> || decoded.any((item) => item is! Map)) {
        throw const FormatException();
      }
    } catch (_) {
      throw FormatException(
        _l10n.backupPreferenceInvalidError('daily_output_groups_v1'),
      );
    }
  }

  static void _validateTemgundrapCatalog(Object? value) {
    if (value == null) return;
    try {
      final decoded = jsonDecode(value as String);
      if (decoded is! Map) {
        throw const FormatException();
      }
    } catch (_) {
      throw FormatException(
        _l10n.backupPreferenceInvalidError('temgundrap_catalog_v1'),
      );
    }
  }

  static void _validateDescriptionTemplates(Object? value) {
    if (value == null) return;
    try {
      final decoded = jsonDecode(value as String);
      if (decoded is! Map) {
        throw const FormatException();
      }
      for (final entry in decoded.entries) {
        if (entry.key is! String ||
            entry.value is! List<Object?> ||
            (entry.value as List<Object?>).any((item) => item is! String)) {
          throw const FormatException();
        }
      }
    } catch (_) {
      throw FormatException(
        _l10n.backupPreferenceInvalidError(
          'temgundrap_description_templates_v1',
        ),
      );
    }
  }

  static void _validateCardOrders(Map<String, Object?> preferences) {
    for (final entry in preferences.entries.where(
      (entry) => isCardOrderKey(entry.key),
    )) {
      final value = entry.value;
      if (value is! List<Object?> ||
          value.any((id) => id is! String || int.tryParse(id) == null)) {
        throw FormatException(_l10n.backupInvalidCardOrderError);
      }
    }
  }
}
