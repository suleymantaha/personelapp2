import 'package:personelapp2/core/database/database.dart';

enum BulkPhoneRowStatus {
  /// Uniquely matched to a personnel record that currently has no phone.
  matched,

  /// Uniquely matched, and the record already stores this exact phone.
  alreadySame,

  /// Uniquely matched, but the record already stores a different phone.
  conflict,

  /// Multiple personnel records matched the same name.
  ambiguous,

  /// No personnel record matched the input name.
  unmatched,

  /// Phone number could not be parsed as a valid Turkish mobile number.
  invalidPhone,
}

class BulkPhoneSourceEntry {
  const BulkPhoneSourceEntry({
    required this.rawName,
    required this.rawPhone,
    this.sourceLineNumber,
  });

  final String rawName;
  final String rawPhone;
  final int? sourceLineNumber;
}

class BulkPhoneMatchRow {
  const BulkPhoneMatchRow({
    required this.rawName,
    required this.rawPhone,
    required this.formattedPhone,
    required this.status,
    required this.selected,
    this.sourceLineNumber,
    this.matchedPersonnel,
    this.candidates = const [],
  });

  final String rawName;
  final String rawPhone;
  final String formattedPhone;
  final BulkPhoneRowStatus status;
  final bool selected;
  final int? sourceLineNumber;
  final PersonelTableData? matchedPersonnel;
  final List<PersonelTableData> candidates;

  bool get hasValidPhone =>
      status != BulkPhoneRowStatus.invalidPhone && formattedPhone.isNotEmpty;

  bool get canApply => selected && hasValidPhone && matchedPersonnel != null;

  BulkPhoneMatchRow copyWith({
    BulkPhoneRowStatus? status,
    bool? selected,
    PersonelTableData? matchedPersonnel,
    bool clearMatched = false,
  }) {
    return BulkPhoneMatchRow(
      rawName: rawName,
      rawPhone: rawPhone,
      formattedPhone: formattedPhone,
      status: status ?? this.status,
      selected: selected ?? this.selected,
      sourceLineNumber: sourceLineNumber,
      matchedPersonnel:
          clearMatched ? null : (matchedPersonnel ?? this.matchedPersonnel),
      candidates: candidates,
    );
  }
}

class BulkPhoneApplyResult {
  const BulkPhoneApplyResult({
    required this.updatedCount,
    required this.skippedCount,
  });

  final int updatedCount;
  final int skippedCount;
}
