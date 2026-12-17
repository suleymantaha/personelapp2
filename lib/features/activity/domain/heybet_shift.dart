import 'dart:ui';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';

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

const _guardDuties = {
  DutyOrLeaveType.ttzaNob,
  DutyOrLeaveType.garajNob,
  DutyOrLeaveType.mebsNob,
  DutyOrLeaveType.kuleNob,
  DutyOrLeaveType.kazanci,
  DutyOrLeaveType.nobetci,
  DutyOrLeaveType.nobSb,
  DutyOrLeaveType.heybetKomutani,
};

bool isGuardDuty(String duty) => _guardDuties
    .contains(TurkishStringNormalizer.toUpperTr(duty.trim()));

String importAssignmentName(String duty, String heading) =>
    isEveningHeybet(duty, heading)
        ? lookupAppLocalizations(const Locale('tr')).bulkImportHeybetEveningCard
        : duty.trim();

String importCardName(String duty, String heading,
    {bool isImageImport = false}) {
  final labels = lookupAppLocalizations(const Locale('tr'));
  final shift = heybetShift(duty, heading);
  if (shift == HeybetShift.evening) return labels.bulkImportHeybetEveningCard;
  if (isGuardDuty(duty)) {
    return labels.bulkImportImageRosterCard;
  }
  return duty.trim();
}
