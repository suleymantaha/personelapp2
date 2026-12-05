import 'dart:ui';

import 'package:personelapp2/l10n/generated/app_localizations.dart';

final _eveningWord = RegExp(r'\bak[şs]am\b', caseSensitive: false);
final _morningWord = RegExp(r'\bsabah\b', caseSensitive: false);

enum HeybetShift { morning, evening }

HeybetShift? heybetShift(String? duty, String heading) {
  if (duty?.trim().toUpperCase() != 'HEYBET') return null;
  if (_eveningWord.hasMatch(heading)) return HeybetShift.evening;
  if (_morningWord.hasMatch(heading)) return HeybetShift.morning;
  return null;
}

bool isEveningHeybet(String? duty, String heading) =>
    heybetShift(duty, heading) == HeybetShift.evening;

String importCardName(String duty, String heading,
    {bool isImageImport = false}) {
  final labels = lookupAppLocalizations(const Locale('tr'));
  final shift = heybetShift(duty, heading);
  if (shift == HeybetShift.evening) return labels.bulkImportHeybetEveningCard;
  if (isImageImport && shift == null) {
    return labels.bulkImportImageRosterCard;
  }
  return duty.trim();
}
