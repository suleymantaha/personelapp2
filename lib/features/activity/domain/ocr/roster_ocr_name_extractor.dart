import 'package:personelapp2/core/utils/military_rank_normalizer.dart';

class RosterOcrExtractedName {
  const RosterOcrExtractedName({
    required this.rawName,
    required this.sourceLineNumber,
    this.rawRank,
    this.activityHint,
    this.sectionDuty,
    this.date,
    this.shift,
  });

  final String rawName;
  final int sourceLineNumber;
  final String? rawRank;
  final String? activityHint;
  final String? sectionDuty;
  final String? date;
  final String? shift;
}

class RosterOcrExtractionResult {
  const RosterOcrExtractionResult({
    required this.names,
    required this.ignoredLineCount,
    this.defaultDate,
    this.titleActivity,
  });

  final List<RosterOcrExtractedName> names;
  final int ignoredLineCount;
  final String? defaultDate;
  final String? titleActivity;

  bool get hasNames => names.isNotEmpty;

  String toBulkImportText() {
    if (names.isEmpty) return '';

    final grouped = <(String?, String), List<RosterOcrExtractedName>>{};
    for (final name in names) {
      final activity =
          _activityFor(name.activityHint) ?? name.sectionDuty ?? 'HEYBET';
      final heading = activity == 'HEYBET' && name.shift != null
          ? '$activity (${name.shift})'
          : activity;
      grouped.putIfAbsent((name.date ?? defaultDate, heading),
          () => <RosterOcrExtractedName>[]).add(name);
    }

    var fallbackIndex = 1;
    final buffer = StringBuffer();
    for (final entry in grouped.entries) {
      final titleParts = <String>[
        if (entry.key.$1 != null) _formatDisplayDate(entry.key.$1!),
        entry.key.$2,
        'İsim Listesi',
      ];
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln(titleParts.join(' '));
      for (final name in entry.value) {
        final rank = (name.rawRank?.trim().isNotEmpty ?? false)
            ? '${name.rawRank!.trim()} '
            : '';
        buffer.writeln('${fallbackIndex++}. $rank${name.rawName}');
      }
    }
    return buffer.toString().trimRight();
  }

  static String? _activityFor(String? hint) {
    final folded = RosterOcrNameExtractor.fold(hint ?? '');
    if (folded == 'hazir kita') return 'HAZIR KITA';
    if (folded == 'guluskur' || folded == 'gulusukur') return 'GÜLÜŞKÜR';
    if (folded == 'heybet') return 'HEYBET';
    if (folded == 'meti') return 'METİ';
    if (folded == 'kazanci') return 'KAZANCI';
    if (folded.contains('garaj')) return 'GARAJ NÖB.';
    if (folded.contains('ttza')) return 'TTZA NÖB.';
    if (folded.contains('mebs')) return 'MEBS NÖB.';
    if (folded.contains('kule')) return 'KULE NÖB.';
    if (folded.contains('nob') &&
        (folded.contains('sb') || folded.contains('subay'))) {
      return 'NÖB. SB.';
    }
    if (folded.contains('nob') || folded.contains('nobet')) return 'NÖBETÇİ';
    return null;
  }

  static String _formatDisplayDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    return '${parts[2]}.${parts[1]}.${parts[0]}';
  }
}

class RosterOcrNameExtractor {
  static RosterOcrExtractionResult extract(String rawText) {
    final names = <RosterOcrExtractedName>[];
    var ignored = 0;
    String? defaultDate;
    String? titleActivity;
    String? sectionDuty;
    String? sectionShift;
    String? currentDate;

    final lines =
        rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');

    for (var i = 0; i < lines.length; i++) {
      final normalized = _normalizeLine(lines[i]);
      final lineNumber = i + 1;
      if (normalized.isEmpty) {
        ignored++;
        continue;
      }

      final date = _extractDate(normalized);
      if (date != null) {
        currentDate = date;
        defaultDate ??= date;
        sectionDuty = null;
        sectionShift = null;
      }
      final lineShift = _shift(normalized);

      final section = _specialSection(fold(normalized));
      if (section != null ||
          _isNonPersonnelLine(normalized) ||
          (lineShift != null && fold(normalized) == fold(lineShift))) {
        if (lineShift != null) sectionShift = lineShift;
        final heading = section ?? _extractTitleActivity(normalized);
        if (heading != null) {
          sectionDuty = heading;
          sectionShift = lineShift;
          titleActivity ??= heading;
        }
        ignored++;
        continue;
      }

      final candidate = _extractNameCandidate(normalized, lineNumber);
      if (candidate == null) {
        final heading = _extractTitleActivity(normalized);
        if (heading != null) {
          sectionDuty = heading;
          sectionShift = lineShift;
          titleActivity ??= heading;
        }
        if (names.isNotEmpty && _isPotentialSurnameLine(normalized)) {
          final prev = names.removeLast();
          names.add(
            RosterOcrExtractedName(
              rawName: '${prev.rawName} ${normalized.trim()}',
              rawRank: prev.rawRank,
              activityHint: prev.activityHint,
              sectionDuty: prev.sectionDuty,
              shift: prev.shift,
              date: prev.date,
              sourceLineNumber: prev.sourceLineNumber,
            ),
          );
          continue;
        }
        ignored++;
        continue;
      }

      names.add(RosterOcrExtractedName(
        rawName: candidate.rawName,
        rawRank: candidate.rawRank,
        sourceLineNumber: candidate.sourceLineNumber,
        activityHint: candidate.activityHint,
        sectionDuty: sectionDuty,
        date: currentDate,
        shift: lineShift ?? sectionShift,
      ));
    }

    return RosterOcrExtractionResult(
      names: List.unmodifiable(_deduplicate(names)),
      ignoredLineCount: ignored,
      defaultDate: defaultDate,
      titleActivity: titleActivity,
    );
  }

  static String? _shift(String text) {
    final match = RegExp(r'\b(sabah|aksam)\b').firstMatch(fold(text));
    if (match == null) return null;
    return match[1] == 'sabah' ? 'SABAH' : 'AKŞAM';
  }

  static String fold(String input) {
    const replacements = {
      'Ç': 'C',
      'Ğ': 'G',
      'İ': 'I',
      'I': 'I',
      'Ö': 'O',
      'Ş': 'S',
      'Ü': 'U',
      'ç': 'c',
      'ğ': 'g',
      'ı': 'i',
      'i': 'i',
      'ö': 'o',
      'ş': 's',
      'ü': 'u',
    };
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString().toLowerCase();
  }

  static String _normalizeLine(String input) => input
      .replaceFirst(RegExp(r'\\\s*$'), '')
      .replaceAll(r'\)', ')')
      .replaceAll('\u00a0', ' ')
      .replaceAll('\t', ' ')
      .replaceAll(
          RegExp(r'[\u200B-\u200F\u202A-\u202E\u2060-\u2064\uFEFF]'), '')
      .replaceAll(RegExp(r'[|]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _isNonPersonnelLine(String line) {
    final folded = fold(line);
    if (RegExp(r'^\d{1,2}[./-]\d{1,2}[./-]\d{4}').hasMatch(line)) {
      return true;
    }
    const labels = [
      's.nu',
      's nu',
      'rutbesi',
      'rütbesi',
      'adi soyadi',
      'adı soyadı',
      'aciklamalar',
      'açıklamalar',
      'gorevli isim cizelgesi',
      'görevli isim çizelgesi',
      'heybet',
      'nobet',
      'nöbet',
      'isim listesi',
      'isim cizelgesi',
      'sayfa',
      'whatsapp image',
      'excel',
    ];
    if (labels.any((label) => folded == fold(label))) return true;
    if (folded.startsWith('sayfa ')) return true;
    if (RegExp(r'^kazanci(?: gorevi)?$').hasMatch(folded)) return true;
    if (_isActivityOnlyLine(line)) return true;
    return false;
  }

  static bool _isActivityOnlyLine(String line) {
    final folded = fold(line).replaceAll(RegExp(r'[^a-z0-9 ]'), ' ').trim();
    if (folded.isNotEmpty &&
        folded.split(RegExp(r'\s+')).every((word) => word == 'meti')) {
      return true;
    }
    const activityWords = {
      'sabah',
      'aksam',
      'ogle',
      'oglen',
      'gece',
      'gunduz',
      'garaj nob',
      'garaj nobet',
      'ttza nob',
      'ttza nobet',
      'mebs nob',
      'kule nob',
      'nob sb',
      'nobetci subay',
      'nobetci subayi',
      'nobetci',
      'heybet komutani',
    };
    return activityWords.contains(folded.replaceAll(RegExp(r'\s+'), ' '));
  }

  static RosterOcrExtractedName? _extractNameCandidate(
    String line,
    int lineNumber,
  ) {
    var working = line;
    working = working.replaceFirst(RegExp(r'^\s*\d+\s*(?:[.)\-:]\s*)*'), '');

    var activityHint = _extractActivityHint(working);
    if (activityHint != null) {
      working = working
          .replaceFirst(_activityHintPattern, ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    // OCR harf/rakam kaymalarını düzelt (örn. 0sman -> Osman, Y1LMAZ -> YILMAZ)
    working = MilitaryRankNormalizer.cleanOcrDigits(working);

    String? rank;
    final rankMatch = _rankPattern.firstMatch(working);
    if (rankMatch != null) {
      rank = MilitaryRankNormalizer.normalizeRank(rankMatch.group(0)!);
      working = working.substring(rankMatch.end).trim();
    } else if (RegExp(r'^uzm\s*\.?\s*j\b', caseSensitive: false)
        .hasMatch(working)) {
      final parsed = MilitaryRankNormalizer.extractRankAndName(working);
      rank = parsed.standardRank;
      working = parsed.cleanName;
    }

    final specialCell = RegExp(
      r'\s+(hazir kita|guluskur|gulusukur|heybet|nobetci)$',
    ).firstMatch(fold(working));
    if (specialCell != null) {
      final name = working.substring(0, specialCell.start).trim();
      if (_looksLikePersonName(name)) {
        working = name;
        activityHint = _specialSection(specialCell[1]!) ??
            (specialCell[1] == 'nobetci' ? 'NÖBETÇİ' : 'HEYBET');
      }
    }

    final withoutMetiCells =
        working.replaceFirst(_trailingMetiCellsPattern, '').trim();
    if (withoutMetiCells != working && _looksLikePersonName(withoutMetiCells)) {
      working = withoutMetiCells;
      activityHint ??= 'METİ';
    }

    final withoutKazanciCells = working
        .replaceFirst(RegExp(r'(?:\s+KAZANCI)+\s*$', caseSensitive: false), '')
        .trim();
    if (withoutKazanciCells != working &&
        _looksLikePersonName(withoutKazanciCells)) {
      working = withoutKazanciCells;
      activityHint ??= 'KAZANCI';
    }

    working = working
        .replaceAll(
            RegExp(r'\b(?:SABAH|AKŞAM|AKSAM|GECE|GÜNDÜZ|GUNDUZ)\b',
                caseSensitive: false),
            ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (!_looksLikePersonName(working, hasRank: rank != null)) return null;
    return RosterOcrExtractedName(
      rawName: working,
      rawRank: rank,
      activityHint: activityHint,
      sourceLineNumber: lineNumber,
    );
  }

  static final RegExp _rankPattern = RegExp(
    r'^(J\s*[.]?\s*(?:(?:Per|İkm|Ikm|Mu|Mhb|Bkm|Asyş|Asys|İst|Ist|İs|Is|Uls|Mly|Tbp|Sağ|Sag|Hrk)\s*[.]?\s*)?'
    r'(?:(?:Asb|Uzm)\s*[.]?\s*(?:Kd\s*[.]?\s*)?'
    r'(?:Ü[.]?Çvş|U[.]?Cv[sş]|Üçvş|Ucv[sş]?|Çvş|Cv[sş]?|Bçvş|Bcvs)|'
    r'Ütğm|Utgm|Tğm|Tgm|Astğm|Astgm|Yzb)\s*[.]?)\s*',
    caseSensitive: false,
  );

  static String? _extractActivityHint(String line) {
    final match = _activityHintPattern.firstMatch(line);
    final value = match?.group(0)?.trim();
    if (value == null) return null;
    final folded = fold(value);
    if (folded.contains('ttza')) return 'TTZA NÖB.';
    if (folded.contains('garaj')) return 'GARAJ NÖB.';
    if (folded.contains('mebs')) return 'MEBS NÖB.';
    if (folded.contains('kule')) return 'KULE NÖB.';
    if (folded.contains('nob') &&
        (folded.contains('sb') || folded.contains('subay'))) {
      return 'NÖB. SB.';
    }
    return value;
  }

  static final RegExp _activityHintPattern = RegExp(
    r'\b(?:(?:GARAJ|TTZA|MEBS|KULE)\s+N[ÖO]B(?:ET[İIıi]?)?|N[ÖO]B\.?\s*SB\.?|N[ÖO]BET[ÇC][İI]\s+SUBAY[İIıi]?|SABAH|AKŞAM|AKSAM|GECE|GÜNDÜZ|GUNDUZ)\b[.]?',
    caseSensitive: false,
  );

  static final RegExp _metiPattern = RegExp(
    r'(?<![A-Za-zÇĞİÖŞÜçğıöşü])MET[İI](?![A-Za-zÇĞİÖŞÜçğıöşü])',
    caseSensitive: false,
  );

  static final RegExp _trailingMetiCellsPattern = RegExp(
    r'(?:\s+MET[İI])+\s*$',
    caseSensitive: false,
  );

  static String? _specialSection(String value) {
    if (value == 'hazir kita') return 'HAZIR KITA';
    if (value == 'guluskur' || value == 'gulusukur') return 'GÜLÜŞKÜR';
    return null;
  }

  static String? _extractTitleActivity(String line) {
    final folded = fold(line);
    final guardDuty =
        RosterOcrExtractionResult._activityFor(_extractActivityHint(line));
    if (guardDuty != null) return guardDuty;
    if (folded.contains('heybet komutani')) return 'HEYBET KOMUTANI';
    if (folded.contains('heybet')) return 'HEYBET';
    if (folded.contains('hazir kita')) return 'HAZIR KITA';
    if (folded.contains('guluskur') || folded.contains('gulusukur')) {
      return 'GÜLÜŞKÜR';
    }
    if (_metiPattern.hasMatch(line)) return 'METİ';
    if (RegExp(r'\bkazanci\b').hasMatch(folded)) return 'KAZANCI';
    if (folded.contains('nobet')) return 'HEYBET';
    if (folded.contains('gorev')) return 'HEYBET';
    return null;
  }

  static String? _extractDate(String line) {
    final match = RegExp(r'(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](\d{4})(?!\d)')
        .firstMatch(line);
    if (match == null) return null;
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';
  }

  static bool _looksLikePersonName(String value, {bool hasRank = false}) {
    final minLen = hasRank ? 3 : 5;
    if (value.length < minLen) return false;
    if (RegExp(r'\d').hasMatch(value)) return false;
    if (!RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(value)) return false;
    final words = value
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().length >= 2)
        .toList();
    final minWords = hasRank ? 1 : 2;
    if (words.length < minWords || words.length > 4) return false;
    final folded = words.map(fold).toSet();
    const blocked = {
      'adi',
      'soyadi',
      'rutbesi',
      'aciklamalar',
      'sayfa',
      'whatsapp',
      'image',
      'excel',
      'cizelgesi',
      'listesi',
      'tarihli',
      'sabah',
      'aksam',
      'gece',
      'garaj',
      'ttza',
      'nob',
      'nobet',
      'nobetci',
    };
    if (folded.any(blocked.contains)) return false;
    return true;
  }

  static List<RosterOcrExtractedName> _deduplicate(
    List<RosterOcrExtractedName> names,
  ) {
    final seen = <String>{};
    final result = <RosterOcrExtractedName>[];
    for (final name in names) {
      final key = fold(name.rawName).replaceAll(RegExp(r'[^a-z0-9]'), '');
      final duty = RosterOcrExtractionResult._activityFor(name.activityHint) ??
          name.sectionDuty ??
          'HEYBET';
      final shift = duty == 'HEYBET' ? name.shift : null;
      if (seen.add('$key|$duty|${name.date}|$shift')) {
        result.add(name);
      }
    }
    return result;
  }

  static bool _isPotentialSurnameLine(String line) {
    if (_isNonPersonnelLine(line)) return false;
    final cleaned = MilitaryRankNormalizer.cleanOcrDigits(line.trim())
        .replaceAll(RegExp(r'^\d+[.)\-:]?\s*'), '');
    final words =
        cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length == 1) {
      final word = words.first;
      return word.length >= 2 &&
          RegExp(r'^[A-Za-zÇĞİÖŞÜçğıöşü]+$').hasMatch(word);
    }
    return false;
  }
}
