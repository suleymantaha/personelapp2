import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';

const String kDefaultRank = 'J.Er';
const String kFallbackSpecialistRank = 'J.Uzm.Çvş.';
const String kCustomRankOption = 'DİĞER / ÖZEL RÜTBE';

/// Standart askeri rütbe seçenekleri listesi (Jandarma kısaltmalı format, kıdem sırasına göre).
const List<String> kAskeriRutbeler = [
  'J.Alb.',
  'J.Yb.',
  'J.Bnb.',
  'J.Yzb.',
  'J.Ütğm.',
  'J.Tğm.',
  'J.Astğm.',
  'J.Asb.Kd.Bçvş.',
  'J.Asb.Bçvş.',
  'J.Asb.Kd.Üçvş.',
  'J.Asb.Üçvş.',
  'J.Asb.Kd.Çvş.',
  'J.Asb.Çvş.',
  'Uzm.J.',
  kFallbackSpecialistRank,
  'J.Söz.Er',
  kDefaultRank,
  kCustomRankOption,
];

final RegExp _ybBranchPattern = RegExp(
  r'^(?:J)?(?:PER|IKM|MU|MHB|BKM|ASYS|IST|ULS|MLY|TBP|SAG|HRK)?YB$',
);

final RegExp _bcvsWordPattern = RegExp(r'(?:^|\s)BCVS(?:\s|$)');

/// Rütbe metnini standart formata dönüştürür.
String normalizeRank(String rawRutbe) {
  final trimmed = rawRutbe.trim();
  if (kAskeriRutbeler.contains(trimmed)) return trimmed;

  final upper = trimmed.toUpperCase().replaceAll(' ', '').replaceAll('.', '');
  for (final rank in kAskeriRutbeler) {
    final rankUpper =
        rank.toUpperCase().replaceAll(' ', '').replaceAll('.', '');
    if (rankUpper == upper ||
        (rankUpper.startsWith('J') && rankUpper.substring(1) == upper)) {
      return rank;
    }
  }

  final asciiSpaced = TurkishStringNormalizer.foldAscii(trimmed)
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), ' ')
      .trim();
  final ascii = asciiSpaced.replaceAll(' ', '');

  // Fallback matching (supports both Turkish diacritics and ASCII OCR variants)
  if (ascii.contains('ALB')) return 'J.Alb.';
  if (ascii.contains('YRB') ||
      ascii.contains('YARBAY') ||
      _ybBranchPattern.hasMatch(ascii)) {
    return 'J.Yb.';
  }
  if (ascii.contains('BNB')) return 'J.Bnb.';
  if (ascii.contains('YZB') || ascii.contains('YUZBASI')) return 'J.Yzb.';
  if (ascii.contains('UTGM')) return 'J.Ütğm.';
  if (ascii.contains('ASTGM')) return 'J.Astğm.';
  if (ascii.contains('TGM') || ascii.contains('TEGMEN')) return 'J.Tğm.';
  if (ascii.contains('KDBCVS')) return 'J.Asb.Kd.Bçvş.';
  if (_bcvsWordPattern.hasMatch(asciiSpaced) || ascii.contains('ASBBCVS')) {
    return 'J.Asb.Bçvş.';
  }
  if (ascii.contains('KDUCVS')) return 'J.Asb.Kd.Üçvş.';
  if (ascii.contains('UCVS')) return 'J.Asb.Üçvş.';
  if (ascii.contains('KDCVS')) return 'J.Asb.Kd.Çvş.';
  if (ascii.contains('ASB') ||
      ascii.contains('ASTSB') ||
      ascii.contains('ASTS')) {
    return 'J.Asb.Çvş.';
  }
  if (ascii.contains('UZMJ') || ascii == 'UZMJANDARMA') {
    return 'Uzm.J.';
  }
  if (ascii.contains('UZM') ||
      ascii.contains('UZCVS') ||
      ascii.contains('UZONB') ||
      ascii == 'UZ') {
    return 'J.Uzm.Çvş.';
  }
  if (ascii.contains('SOZER')) return 'J.Söz.Er';
  if (ascii == 'ER') return 'J.Er';

  return trimmed;
}

/// Rütbe kıdem ağırlığı hesaplama yardımcı fonksiyonu.
/// Ağırlığı küçük olan rütbe üsttedir (Kıdemlidir).
int getRankWeight(String rutbe) {
  final normalized = normalizeRank(rutbe);
  final index = kAskeriRutbeler.indexOf(normalized);

  if (index != -1) {
    return (index + 1) * 10;
  }

  return 300; // Tanımlanamayan rütbeler en sona gider.
}

/// Evrak özet tabloları için rütbe gruplaması ve sayım yardımcısı.
class RankSummaryCounts {
  const RankSummaryCounts({
    required this.subayCount,
    required this.astsubayCount,
    required this.uzmanJandarmaCount,
    required this.uzmanErbasCount,
    required this.erCount,
    required this.totalCount,
  });

  factory RankSummaryCounts.calculate(List<String> rawRanks) {
    var subay = 0;
    var astsubay = 0;
    var uzmJ = 0;
    var uzmErbas = 0;
    var er = 0;

    for (final raw in rawRanks) {
      final norm = normalizeRank(raw);
      final weight = getRankWeight(norm);

      if (weight <= 70) {
        subay++;
      } else if (weight <= 130) {
        astsubay++;
      } else if (norm == 'Uzm.J.' || norm.contains('Uzm.J')) {
        uzmJ++;
      } else if (norm == 'J.Uzm.Çvş.' || norm.contains('Uzm')) {
        uzmErbas++;
      } else {
        er++;
      }
    }

    return RankSummaryCounts(
      subayCount: subay,
      astsubayCount: astsubay,
      uzmanJandarmaCount: uzmJ,
      uzmanErbasCount: uzmErbas,
      erCount: er,
      totalCount: rawRanks.length,
    );
  }

  final int subayCount;
  final int astsubayCount;
  final int uzmanJandarmaCount;
  final int uzmanErbasCount;
  final int erCount;
  final int totalCount;

  int get uzmanCount => uzmanJandarmaCount + uzmanErbasCount;

  int get digerCount => totalCount - subayCount - astsubayCount - uzmanCount;
}
