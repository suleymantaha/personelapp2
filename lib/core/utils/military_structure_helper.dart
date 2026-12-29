import 'dart:ui' show Locale;

import 'package:personelapp2/core/utils/military_duty_order_helper.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

export 'military_duty_order_helper.dart';

class MilitaryStructureHelper {
  static const String defaultUnit = 'Asayiş Timi';
  static const List<String> commonUnits = [
    "1'inci Bl.",
    "2'nci Bl.",
    "3'üncü Bl.",
    "1'inci Bl. K.H",
    "2'nci Bl. K.H",
    "3'üncü Bl. K.H",
    'K.H',
  ];

  /// Official Jandarma Squad/Tim ordering
  static const List<String> officialSquadOrder = [
    'Nöbet Heyeti',
    'K.H',
    "1'inci Bl. K.H",
    '1-B Timi',
    '2-B Timi',
    '3-B Timi',
    '4-B Timi',
    "2'nci Bl. K.H",
    '5-B Timi',
    '6-B Timi',
    '7-B Timi',
    '8-B Timi',
    "3'üncü Bl. K.H",
    '9-B Timi',
    '10-B Timi',
    '11-B Timi',
    '12-B Timi',
    'METİ Timi',
  ];

  static int? _teamNumber(String value) {
    final normalized = value.toUpperCase().replaceAll('İ', 'I').trim();
    final match = RegExp(
      r'(?:^|\D)(1[0-2]|[1-9])\s*(?:[-/]|\.?\s*TIM)',
    ).firstMatch(normalized);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  static String? _companyHqNumber(String upper) {
    if (upper.contains("1'INCI BL. K.H") ||
        upper.contains("1'INCI BÖLÜK K.H") ||
        upper.contains('1. BL. K.H') ||
        upper.contains('1. BL K.H') ||
        upper.contains('1. BÖLÜK K.H') ||
        upper.contains('1.BL.K.H')) {
      return "1'inci Bl.";
    }
    if (upper.contains("2'NCI BL. K.H") ||
        upper.contains("2'NCI BÖLÜK K.H") ||
        upper.contains('2. BL. K.H') ||
        upper.contains('2. BL K.H') ||
        upper.contains('2. BÖLÜK K.H') ||
        upper.contains('2.BL.K.H')) {
      return "2'nci Bl.";
    }
    if (upper.contains("3'ÜNCÜ BL. K.H") ||
        upper.contains("3'ÜNCÜ BÖLÜK K.H") ||
        upper.contains('3. BL. K.H') ||
        upper.contains('3. BL K.H') ||
        upper.contains('3. BÖLÜK K.H') ||
        upper.contains('3.BL.K.H')) {
      return "3'üncü Bl.";
    }
    return null;
  }

  /// Maps squad/tim name or raw birlik text to its parent Jandarma Bölük title.
  static String getBolukName(String timOrBirlik) {
    final s = timOrBirlik.toUpperCase().replaceAll('İ', 'I').trim();

    final companyFromHq = _companyHqNumber(s);
    if (companyFromHq != null) return companyFromHq;

    if (s == 'K.H' ||
        s == 'KH' ||
        s.contains('TABUR K.H') ||
        s.contains('KARARGAH') ||
        s.contains('METI')) {
      return 'K.H';
    }

    final teamNumber = _teamNumber(s);
    if (teamNumber != null) {
      if (teamNumber <= 4) return "1'inci Bl.";
      if (teamNumber <= 8) return "2'nci Bl.";
      return "3'üncü Bl.";
    }

    if (RegExp(r'(?:^|\D)[1-4]-B').hasMatch(s) ||
        s.contains('1. BÖLÜK') ||
        s.contains("1'INCI")) {
      return "1'inci Bl.";
    } else if (RegExp(r'(?:^|\D)[5-8]-B').hasMatch(s) ||
        s.contains('2. BÖLÜK') ||
        s.contains("2'NCI")) {
      return "2'nci Bl.";
    } else if (RegExp(r'(?:^|\D)(?:9|10|11|12)-B').hasMatch(s) ||
        s.contains('3. BÖLÜK') ||
        s.contains("3'ÜNCÜ")) {
      return "3'üncü Bl.";
    }

    return timOrBirlik.isNotEmpty ? timOrBirlik : defaultUnit;
  }

  static int getDutyCategoryOrder(String duty) =>
      MilitaryDutyOrderHelper.getDutyCategoryOrder(duty);

  static int getNobetHeyetiDutyOrder(String duty) =>
      MilitaryDutyOrderHelper.getNobetHeyetiDutyOrder(duty);

  static String getDigerCellText(String duty, {String? aciklama}) =>
      MilitaryDutyOrderHelper.getDigerCellText(duty, aciklama: aciklama);

  static String getRosterGroupCode(String duty) =>
      MilitaryDutyOrderHelper.getRosterGroupCode(duty);

  static bool isNobetciHeyetiDuty(String duty) =>
      MilitaryDutyOrderHelper.isNobetciHeyetiDuty(duty);

  /// Maps raw squad/tim or birlik text to its official standardized Jandarma squad name.
  static String getOfficialBirlikName(String timOrBirlik, {String? duty}) {
    if (duty != null && isNobetciHeyetiDuty(duty)) {
      return 'Nöbet Heyeti';
    }

    final s = timOrBirlik.trim();
    if (s.isEmpty) return 'K.H';

    final upper = TurkishStringNormalizer.toUpperDotless(s);
    final lowerTr = TurkishStringNormalizer.toLowerTr(s);

    if (upper.contains('NÖBET HEYETI') || upper.contains('NOBET HEYETI')) {
      return 'Nöbet Heyeti';
    }

    for (final official in officialSquadOrder) {
      if (TurkishStringNormalizer.toLowerTr(official) == lowerTr) {
        return official;
      }
    }

    final companyFromHq = _companyHqNumber(upper);
    if (companyFromHq != null) return '$companyFromHq K.H';

    if (upper.contains('K.H') ||
        upper.contains('KH') ||
        upper.contains('KARARGAH')) {
      return 'K.H';
    }

    if (upper.contains('METI')) return 'METİ Timi';

    final teamNumber = _teamNumber(upper);
    if (teamNumber != null) return '$teamNumber-B Timi';

    return timOrBirlik;
  }

  /// Returns the unit label used in PDF/Excel rosters.
  ///
  /// Regular duties are listed by team. Hazır Kıta and Gülüşkür are the only
  /// duty groups that are listed by their parent company.
  static String getRosterBirlikName({
    required String timName,
    required String birlik,
    required String duty,
  }) {
    if (isNobetciHeyetiDuty(duty)) return 'Nöbet Heyeti';

    final dutyUpper = duty.toUpperCase().trim();
    final isCompanyDuty = dutyUpper.contains('HAZIR KITA') ||
        dutyUpper.contains('HAZIRKITA') ||
        dutyUpper.contains('GÜLÜŞKÜR') ||
        dutyUpper.contains('GULUSKUR');
    final unknownSquad = lookupAppLocalizations(const Locale('tr'))
        .activityDetailUnknownSquadHistory;
    final teamOrFallback =
        (timName.trim().isNotEmpty && timName != unknownSquad)
            ? timName
            : (birlik.trim().isNotEmpty ? birlik : unknownSquad);

    if (isCompanyDuty) {
      return getBolukName(teamOrFallback);
    }
    return getOfficialBirlikName(teamOrFallback, duty: duty);
  }

  /// Returns weight/index for sorting squads according to official military order.
  static int getSquadOrderWeight(String squadName, {String? duty}) {
    final officialName = getOfficialBirlikName(squadName, duty: duty);

    // Special-duty rows use parent-company labels. Keep consecutive blocks
    // required by PDF/Excel cell merging.
    final companyIndex = const {
      "1'inci Bl.": 2,
      "2'nci Bl.": 7,
      "3'üncü Bl.": 12,
    }[officialName];
    if (companyIndex != null) return companyIndex;

    final idx = officialSquadOrder.indexOf(officialName);
    if (idx != -1) return idx;

    final normalizedSquad = TurkishStringNormalizer.toLowerTr(squadName.trim());
    for (var i = 0; i < officialSquadOrder.length; i++) {
      if (TurkishStringNormalizer.toLowerTr(officialSquadOrder[i]) ==
          normalizedSquad) {
        return i;
      }
    }
    return 999;
  }
}
