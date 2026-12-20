import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/military_rank_normalizer.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_models.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';

class BulkPhoneAssignService {
  const BulkPhoneAssignService._();

  static final RegExp _phoneCandidateRegex = RegExp(
    r'(?:\+?90[\s\-.()]*)?0?[\s\-.()]*5\d{2}[\s\-.()]*\d{3}[\s\-.()]*\d{2}[\s\-.()]*\d{2}',
  );

  static final RegExp _delimiterRegex = RegExp(r'[\t;,]+');

  static final Set<String> _headerTokens = {
    'ad soyad', 'adi soyadi', 'ad', 'soyad', 'isim', 'personel',
    'telefon', 'tel', 'gsm', 'numara', 'phone',
  };

  /// Parses pasted lines such as `Ahmet Yılmaz 0532 111 22 33`,
  /// `J.Asb.Üçvş. Mehmet Kaya\t+90 555 444 33 22`, or `05331234567 - Ali Demir`.
  static List<BulkPhoneSourceEntry> parseText(String text) {
    final entries = <BulkPhoneSourceEntry>[];
    final lines = text.split(RegExp(r'\r?\n'));
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i].trim();
      if (raw.isEmpty) continue;
      final entry = _parseLine(raw, lineNumber: i + 1);
      if (entry != null) entries.add(entry);
    }
    return entries;
  }

  /// Parses tabular rows from Excel (.xlsx) or CSV files, detecting columns
  /// automatically and skipping header rows.
  static List<BulkPhoneSourceEntry> parseTableRows(List<List<String>> rows) {
    final entries = <BulkPhoneSourceEntry>[];
    int? nameCol;
    int? phoneCol;

    for (var i = 0; i < rows.length; i++) {
      final cells = rows[i].map((c) => c.trim()).toList(growable: false);
      if (cells.every((c) => c.isEmpty)) continue;

      if (i == 0 && _looksLikeHeader(cells)) {
        for (var c = 0; c < cells.length; c++) {
          final norm = BulkImportLearningService.normalizeName(cells[c]);
          if (nameCol == null &&
              (norm.contains('ad') || norm.contains('isim') || norm.contains('personel'))) {
            nameCol = c;
          }
          if (phoneCol == null &&
              (norm.contains('tel') || norm.contains('gsm') || norm.contains('numara') || norm.contains('phone'))) {
            phoneCol = c;
          }
        }
        continue;
      }

      if (nameCol != null && phoneCol != null && nameCol < cells.length && phoneCol < cells.length) {
        final name = cells[nameCol];
        final phone = cells[phoneCol];
        if (name.isEmpty && phone.isEmpty) continue;
        entries.add(BulkPhoneSourceEntry(rawName: name, rawPhone: phone, sourceLineNumber: i + 1));
        continue;
      }

      final entry = _parseLine(cells.join('\t'), lineNumber: i + 1);
      if (entry != null) entries.add(entry);
    }
    return entries;
  }

  static List<BulkPhoneMatchRow> matchEntries(
    List<BulkPhoneSourceEntry> entries,
    List<PersonelTableData> personnel, {
    bool overwriteExisting = false,
  }) {
    final byNormalizedName = <String, List<PersonelTableData>>{};
    final byTokenKey = <String, List<PersonelTableData>>{};

    for (final person in personnel) {
      final norm = BulkImportLearningService.normalizeName(person.adSoyad);
      if (norm.isNotEmpty) {
        (byNormalizedName[norm] ??= []).add(person);
        final tokenKey = _sortedTokenKey(norm);
        (byTokenKey[tokenKey] ??= []).add(person);
      }
    }

    final rows = <BulkPhoneMatchRow>[];
    for (final entry in entries) {
      final cleanName = _cleanName(entry.rawName);
      if (cleanName.isEmpty) continue;

      final validPhone = _extractValidPhone(entry.rawPhone);
      if (validPhone == null) {
        rows.add(BulkPhoneMatchRow(
          rawName: entry.rawName.trim(),
          rawPhone: entry.rawPhone.trim(),
          formattedPhone: '',
          status: BulkPhoneRowStatus.invalidPhone,
          selected: false,
          sourceLineNumber: entry.sourceLineNumber,
        ));
        continue;
      }

      final norm = BulkImportLearningService.normalizeName(cleanName);
      final candidates =
          byNormalizedName[norm] ?? byTokenKey[_sortedTokenKey(norm)] ?? const [];

      if (candidates.isEmpty) {
        rows.add(BulkPhoneMatchRow(
          rawName: entry.rawName.trim(),
          rawPhone: entry.rawPhone.trim(),
          formattedPhone: validPhone,
          status: BulkPhoneRowStatus.unmatched,
          selected: false,
          sourceLineNumber: entry.sourceLineNumber,
        ));
        continue;
      }

      if (candidates.length > 1) {
        rows.add(BulkPhoneMatchRow(
          rawName: entry.rawName.trim(),
          rawPhone: entry.rawPhone.trim(),
          formattedPhone: validPhone,
          status: BulkPhoneRowStatus.ambiguous,
          selected: false,
          sourceLineNumber: entry.sourceLineNumber,
          candidates: candidates,
        ));
        continue;
      }

      final person = candidates.single;
      final status = classifyMatch(person, validPhone);
      final selected = status == BulkPhoneRowStatus.matched ||
          (status == BulkPhoneRowStatus.conflict && overwriteExisting);

      rows.add(BulkPhoneMatchRow(
        rawName: entry.rawName.trim(),
        rawPhone: entry.rawPhone.trim(),
        formattedPhone: validPhone,
        status: status,
        selected: selected,
        sourceLineNumber: entry.sourceLineNumber,
        matchedPersonnel: person,
        candidates: candidates,
      ));
    }
    return rows;
  }

  /// Evaluates status when assigning [formattedPhone] to [person].
  static BulkPhoneRowStatus classifyMatch(
    PersonelTableData person,
    String formattedPhone,
  ) {
    final currentDigits =
        TemgundrapFormatters.normalizePhone(person.telefon ?? '');
    if (currentDigits.isEmpty) return BulkPhoneRowStatus.matched;
    final nextDigits = TemgundrapFormatters.normalizePhone(formattedPhone);
    if (currentDigits == nextDigits) return BulkPhoneRowStatus.alreadySame;
    return BulkPhoneRowStatus.conflict;
  }

  /// Builds a deduplicated `personnelId -> formattedPhone` map for saving.
  /// Later selected rows for the same person win cleanly.
  static Map<int, String> buildUpdatesMap(List<BulkPhoneMatchRow> rows) {
    final updates = <int, String>{};
    for (final row in rows) {
      if (!row.canApply) continue;
      updates[row.matchedPersonnel!.id] = row.formattedPhone;
    }
    return updates;
  }

  static BulkPhoneSourceEntry? _parseLine(String line, {int? lineNumber}) {
    final cleanedLine = line.trim();
    if (cleanedLine.isEmpty) return null;

    if (_delimiterRegex.hasMatch(cleanedLine)) {
      final parts = cleanedLine
          .split(_delimiterRegex)
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList(growable: false);
      if (parts.length >= 2) {
        final phonePartIndex = parts.indexWhere(
          (p) => _phoneCandidateRegex.hasMatch(p),
        );
        if (phonePartIndex != -1) {
          final phoneMatch = _phoneCandidateRegex
              .firstMatch(parts[phonePartIndex])!
              .group(0)!;
          final nameParts = [
            for (var i = 0; i < parts.length; i++)
              if (i != phonePartIndex && !RegExp(r'^\d+[.)]?$').hasMatch(parts[i]))
                parts[i],
          ];
          if (nameParts.isNotEmpty) {
            return BulkPhoneSourceEntry(
              rawName: nameParts.join(' '),
              rawPhone: phoneMatch,
              sourceLineNumber: lineNumber,
            );
          }
        }
        if (_looksLikeHeader(parts)) return null;
        return BulkPhoneSourceEntry(
          rawName: parts.first,
          rawPhone: parts.last,
          sourceLineNumber: lineNumber,
        );
      }
    }

    final match = _phoneCandidateRegex.firstMatch(cleanedLine);
    if (match == null) {
      if (_looksLikeHeader([cleanedLine])) return null;
      return BulkPhoneSourceEntry(
        rawName: cleanedLine,
        rawPhone: '',
        sourceLineNumber: lineNumber,
      );
    }

    final phone = match.group(0)!;
    final name = cleanedLine
        .replaceFirst(phone, ' ')
        .replaceAll(RegExp(r'[\-:|/\\]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (name.isEmpty) return null;
    return BulkPhoneSourceEntry(
      rawName: name,
      rawPhone: phone,
      sourceLineNumber: lineNumber,
    );
  }

  static String? _extractValidPhone(String rawPhone) {
    final candidate =
        _phoneCandidateRegex.firstMatch(rawPhone)?.group(0) ?? rawPhone;
    if (!TemgundrapFormatters.isValidTurkishMobile(candidate)) return null;
    return TemgundrapFormatters.phone(candidate);
  }

  static String _cleanName(String raw) {
    final stripped = raw
        .replaceAll(RegExp(r'[\-:|/\\]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (stripped.isEmpty) return '';
    final parsed = MilitaryRankNormalizer.extractRankAndName(stripped);
    return parsed.cleanName.trim().isEmpty ? stripped : parsed.cleanName.trim();
  }

  static String _sortedTokenKey(String normalizedName) {
    final tokens = normalizedName
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList()
      ..sort();
    return tokens.join(' ');
  }

  static bool _looksLikeHeader(List<String> cells) {
    if (cells.isEmpty) return false;
    final joined = cells
        .map(BulkImportLearningService.normalizeName)
        .where((c) => c.isNotEmpty)
        .toList();
    if (joined.isEmpty) return false;
    return joined.any(_headerTokens.contains) &&
        !cells.any((c) => _phoneCandidateRegex.hasMatch(c));
  }
}
