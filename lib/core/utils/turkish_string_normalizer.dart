/// Locale-safe Turkish string case conversion and ASCII folding helpers.
///
/// Dart's built-in [String.toUpperCase] and [String.toLowerCase] are
/// locale-independent: `'i'.toUpperCase()` yields `'I'` (not `'İ'`) and
/// `'İ'.toLowerCase()` yields `'i\u0307'`. Use these helpers whenever
/// normalizing or comparing Turkish domain labels.
class TurkishStringNormalizer {
  const TurkishStringNormalizer._();

  /// Converts [input] to Turkish uppercase (`i` -> `İ`, `ı` -> `I`).
  static String toUpperTr(String input) {
    return input
        .replaceAll('\u0307', '')
        .replaceAll('i', 'İ')
        .replaceAll('ı', 'I')
        .toUpperCase();
  }

  /// Converts [input] to Turkish lowercase (`İ` -> `i`, `I` -> `ı`).
  static String toLowerTr(String input) {
    return input
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .replaceAll('\u0307', '')
        .toLowerCase();
  }

  /// Converts [input] to Turkish uppercase and folds `İ` -> `I` for
  /// dot-insensitive uppercase matching (`İ`/`I`/`i`/`ı` all map to `I`).
  static String toUpperDotless(String input) {
    return toUpperTr(input).replaceAll('İ', 'I');
  }

  /// Converts [input] to lowercase and folds Turkish diacritics to ASCII
  /// (`ı` -> `i`, `ğ` -> `g`, `ş` -> `s`, `ç` -> `c`, `ö` -> `o`, `ü` -> `u`).
  static String foldAscii(String input) {
    return toLowerTr(input)
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ş', 's')
        .replaceAll('ç', 'c')
        .replaceAll('ö', 'o')
        .replaceAll('ü', 'u');
  }
}
