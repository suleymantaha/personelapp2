import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';

class PersonnelFuzzyMatcher {

  PersonnelFuzzyMatcher(this.database);
  final AppDatabase database;

  Future<List<ParsedActivityBlock>> matchBlocks(
    List<ParsedActivityBlock> blocks,
  ) async {
    final allPersonnel = await database.select(database.personelTable).get();

    final matchedBlocks = <ParsedActivityBlock>[];

    for (final block in blocks) {
      final matchedPersonnelList = <ParsedPersonnelItem>[];

      for (final item in block.personnelList) {
        final matchedItem = _matchPersonnel(item, allPersonnel);
        matchedPersonnelList.add(matchedItem);
      }

      matchedBlocks.add(block.copyWith(personnelList: matchedPersonnelList));
    }

    return matchedBlocks;
  }

  ParsedPersonnelItem _matchPersonnel(
      ParsedPersonnelItem item,
      List<PersonelTableData> dbList,
    ) {
      if (dbList.isEmpty) return item;

      final rawNameClean = sanitizeString(item.rawName);
      final rawTokens = _tokenize(rawNameClean);

      // 1. Exact Name Match (exact after sanitization)
      for (final p in dbList) {
        final dbNameClean = sanitizeString(p.adSoyad);
        if (dbNameClean == rawNameClean) {
        return item.copyWith(
          matchedPersonnelId: p.id,
          matchedAdSoyad: p.adSoyad,
          matchedRutbe: p.rutbe,
          matchedTimId: p.timId,
          matchConfidence: 1.0,
        );
      }
    }

    // 2. Exact Token Set Match (all tokens match, order-independent)
        for (final p in dbList) {
          final dbTokens = _tokenize(sanitizeString(p.adSoyad));
          if (_tokenSetsEqual(rawTokens, dbTokens)) {
        return item.copyWith(
          matchedPersonnelId: p.id,
          matchedAdSoyad: p.adSoyad,
          matchedRutbe: p.rutbe,
          matchedTimId: p.timId,
          matchConfidence: 0.95,
        );
      }
    }

    // 3. Fuzzy Token Match (Levenshtein/Jaro-Winkler on tokens)
        PersonelTableData? bestFuzzyMatch;
        double bestFuzzyScore = 0.0;

        for (final p in dbList) {
          final dbNameClean = sanitizeString(p.adSoyad);
          final dbTokens = _tokenize(dbNameClean);
      
          final fuzzyScore = _fuzzyTokenMatchScore(rawTokens, dbTokens);
          if (fuzzyScore > bestFuzzyScore && fuzzyScore >= 0.7) {
            bestFuzzyScore = fuzzyScore;
            bestFuzzyMatch = p;
          }
        }

    if (bestFuzzyMatch != null) {
      return item.copyWith(
        matchedPersonnelId: bestFuzzyMatch.id,
        matchedAdSoyad: bestFuzzyMatch.adSoyad,
        matchedRutbe: bestFuzzyMatch.rutbe,
        matchedTimId: bestFuzzyMatch.timId,
        matchConfidence: 0.8 + (bestFuzzyScore * 0.15),
      );
    }

    // 4. Initial + Surname Match (e.g., "S. Taha BİRİNCİ" vs "TAHA BİRİNCİ")
        final initialSurnameMatch = _matchInitialSurname(rawTokens, dbList);
        if (initialSurnameMatch != null) {
          return item.copyWith(
            matchedPersonnelId: initialSurnameMatch.id,
            matchedAdSoyad: initialSurnameMatch.adSoyad,
            matchedRutbe: initialSurnameMatch.rutbe,
            matchedTimId: initialSurnameMatch.timId,
            matchConfidence: 0.85,
          );
        }

        // 5. Partial Token Overlap Match (at least 2 tokens or surname+name match)
        PersonelTableData? bestPartialMatch;
        double bestPartialScore = 0.0;

        for (final p in dbList) {
          final dbTokens = _tokenize(sanitizeString(p.adSoyad));
          final overlapScore = _tokenOverlapScore(rawTokens, dbTokens);
      
          if (overlapScore > bestPartialScore && overlapScore >= 0.5) {
            bestPartialScore = overlapScore;
            bestPartialMatch = p;
          }
        }

    if (bestPartialMatch != null) {
      return item.copyWith(
        matchedPersonnelId: bestPartialMatch.id,
        matchedAdSoyad: bestPartialMatch.adSoyad,
        matchedRutbe: bestPartialMatch.rutbe,
        matchedTimId: bestPartialMatch.timId,
        matchConfidence: 0.6 + (bestPartialScore * 0.3),
      );
    }

    return item;
  }

  // Turkish character normalization + tokenization - PUBLIC for external use
    static String sanitizeString(String input) {
      return input
          .toLowerCase()
          .replaceAll('ı', 'i')
          .replaceAll('ğ', 'g')
          .replaceAll('ü', 'u')
          .replaceAll('ş', 's')
          .replaceAll('ö', 'o')
          .replaceAll('ç', 'c')
          .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
          .trim();
    }

  static List<String> _tokenize(String sanitized) {
    return sanitized
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static bool _tokenSetsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final aSet = a.toSet();
    final bSet = b.toSet();
    return aSet.containsAll(bSet);
  }

  // Fuzzy token matching using Levenshtein distance (via fuzzy package)
  static double _fuzzyTokenMatchScore(List<String> queryTokens, List<String> targetTokens) {
    if (queryTokens.isEmpty || targetTokens.isEmpty) return 0.0;
    
    double totalScore = 0.0;
    int matchedCount = 0;

    for (final qToken in queryTokens) {
      double bestTokenScore = 0.0;
      
      for (final tToken in targetTokens) {
        // Use fuzzy package for Levenshtein-based similarity
        final similarity = _levenshteinSimilarity(qToken, tToken);
        // Also check Jaro-Winkler for better prefix matching
        final jaroScore = _jaroWinklerSimilarity(qToken, tToken);
        final tokenScore = (similarity + jaroScore) / 2;
        
        if (tokenScore > bestTokenScore) {
          bestTokenScore = tokenScore;
        }
      }
      
      // Only count as matched if similarity is high enough
      if (bestTokenScore >= 0.7) {
        totalScore += bestTokenScore;
        matchedCount++;
      }
    }

    if (matchedCount == 0) return 0.0;
    
    // Average score weighted by match ratio
    final matchRatio = matchedCount / queryTokens.length;
    return (totalScore / matchedCount) * matchRatio;
  }

  // Levenshtein similarity (0.0 - 1.0)
  static double _levenshteinSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    
    final distance = _levenshteinDistance(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    return 1.0 - (distance / maxLen);
  }

  static int _levenshteinDistance(String a, String b) {
    final aLen = a.length;
    final bLen = b.length;
    
    if (aLen == 0) return bLen;
    if (bLen == 0) return aLen;
    
    final matrix = List.generate(aLen + 1, (i) => List.filled(bLen + 1, 0));
    
    for (int i = 0; i <= aLen; i++) matrix[i][0] = i;
    for (int j = 0; j <= bLen; j++) matrix[0][j] = j;
    
    for (int i = 1; i <= aLen; i++) {
      for (int j = 1; j <= bLen; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1,      // deletion
          matrix[i][j - 1] + 1,      // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }
    
    return matrix[aLen][bLen];
  }

  // Jaro-Winkler similarity (better for prefix matching like initials)
  static double _jaroWinklerSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    
    final matchWindow = (a.length > b.length ? a.length : b.length) ~/ 2 - 1;
    final aMatches = List.filled(a.length, false);
    final bMatches = List.filled(b.length, false);
    
    int matches = 0;
    int transpositions = 0;
    
    for (int i = 0; i < a.length; i++) {
      final start = (i - matchWindow).clamp(0, b.length - 1);
      final end = (i + matchWindow + 1).clamp(0, b.length);
      
      for (int j = start; j < end; j++) {
        if (!bMatches[j] && a[i] == b[j]) {
          aMatches[i] = true;
          bMatches[j] = true;
          matches++;
          break;
        }
      }
    }
    
    if (matches == 0) return 0.0;
    
    int k = 0;
    for (int i = 0; i < a.length; i++) {
      if (!aMatches[i]) continue;
      while (!bMatches[k]) k++;
      if (a[i] != b[k]) transpositions++;
      k++;
    }
    
    final m = matches.toDouble();
    final jaro = (m / a.length + m / b.length + (m - transpositions / 2.0) / m) / 3.0;
    
    // Winkler prefix bonus (up to 4 chars)
    int prefix = 0;
    for (int i = 0; i < (a.length < 4 ? a.length : 4); i++) {
      if (a[i] == b[i]) prefix++;
      else break;
    }
    
    return jaro + (0.1 * prefix * (1.0 - jaro));
  }

  // Initial + Surname matching (e.g., "S. Taha BİRİNCİ" vs "TAHA BİRİNCİ")
  static PersonelTableData? _matchInitialSurname(List<String> queryTokens, List<PersonelTableData> dbList) {
    if (queryTokens.length < 2) return null;
    
    // Check if first token is a single character (initial)
    final firstToken = queryTokens.first;
    if (firstToken.length != 1) return null;
    
    final querySurnameTokens = queryTokens.skip(1).toList();
    
    for (final p in dbList) {
          final dbTokens = _tokenize(sanitizeString(p.adSoyad));
      if (dbTokens.length < 2) continue;
      
      final dbSurnameTokens = dbTokens.sublist(1);
      
      // Check if surname tokens match (fuzzy)
      double surnameScore = 0.0;
      if (querySurnameTokens.length == dbSurnameTokens.length) {
        int matched = 0;
        for (int i = 0; i < querySurnameTokens.length; i++) {
          final sim = _levenshteinSimilarity(querySurnameTokens[i], dbSurnameTokens[i]);
          if (sim >= 0.8) matched++;
        }
        surnameScore = matched / querySurnameTokens.length;
      }
      
      if (surnameScore >= 0.8) {
        return p;
      }
    }
    
    return null;
  }

  // Token overlap score (Jaccard-like)
  static double _tokenOverlapScore(List<String> a, List<String> b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    
    final aSet = a.toSet();
    final bSet = b.toSet();
    final intersection = aSet.intersection(bSet).length;
    final union = aSet.union(bSet).length;
    
    return intersection / union;
  }
}
