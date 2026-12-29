// ignore_for_file: avoid_print
import 'dart:io';

void main(List<String> args) {
  final writeReport = args.contains('--write-report');
  final dir = Directory('lib');
  final turkishCharRegex = RegExp(r'[çÇğĞıİöÖşŞüÜ]');
  final commonTurkishWordsRegex = RegExp(
    r'\b(kaydet|sil|iptal|vazgec|vazgeç|tamam|onayla|sec|seç|tarih|personel|tim|faaliyet|ekle|duzenle|düzenle|kapat|yukle|yükle|arsiv|arşiv|rapor|yazdir|yazdır|hata|uyari|uyarı|basarili|başarılı|bilgi|gorev|görev|komutan|ara|filtre|tumunu|tümünü|yeni|durum|ayarlar|cikis|çıkış|lutfen|lütfen|gerekli|emin|misiniz|evet|hayir|hayır|kuvvet|zaman|alan|birlik)\b',
    caseSensitive: false,
  );
  final uiSinkRegex = RegExp(
    r'(\bText\s*\(|\bTooltip\s*\(|\bSnackBar\s*\(|AppNotifications\.|\bModernActionOption\s*\(|\bTab\s*\([^)]*text\s*:|\b(?:labelText|hintText|errorText|helperText|helpText|confirmText|cancelText|confirmButtonText)\s*:)',
  );
  final stringLiteralRegex = RegExp(
    r"""(?:'([^'\\]*(?:\\.[^'\\]*)*)'|"([^"\\]*(?:\\.[^"\\]*)*)")""",
  );
  final interpolationRegex = RegExp(r'\$\{[^}]*\}|\$[a-zA-Z0-9_]+');
  final purePunctOrSymbolRegex = RegExp(
    r'^[\s0-9.,:;!?\-+*/|\\()\[\]{}<>=#@&%"`~•·—–−→✓↗📍]+$',
  );
  const canonicalCodes = {
    'İZ', 'İST', 'RAP', 'SVK', 'X', 'B', 'P',
    'İZİN', 'İSTİRAHAT', 'RAPOR', 'SEVK',
    'İZİNLİ', 'İSTİRAHATLİ', 'RAPORLU', 'GÖREVLİ', 'NÖBETÇİ', 'NÖBET', 'DİĞER',
    'onaylandi', 'beklemede', 'reddedildi', 'yönetici', 'tim_komutani',
  };

  final uiFilesWithHardcoded = <String, List<String>>{};
  final otherFilesWithHardcoded = <String, List<String>>{};

  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (!path.endsWith('.dart') ||
        path.contains('.dart_tool/') ||
        path.contains('/generated/') ||
        path.endsWith('.g.dart') ||
        path.endsWith('.freezed.dart') ||
        path.endsWith('_previews.dart')) {
      continue;
    }

    final lines = entity.readAsLinesSync();
    final matches = <String>[];
    final isUiFile = path == 'lib/main.dart' ||
        path.contains('/presentation/') ||
        path.contains('/widgets/') ||
        path.contains('/dialogs/') ||
        path.contains('/screens/') ||
        path.contains('/notifications/');

    var inPreviewBlock = false;
    var previewBraceDepth = 0;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.startsWith('@Preview(')) {
        inPreviewBlock = true;
        previewBraceDepth = 0;
        continue;
      }
      if (inPreviewBlock) {
        for (final ch in line.codeUnits) {
          if (ch == 123) previewBraceDepth++;
          if (ch == 125) previewBraceDepth--;
        }
        if (previewBraceDepth <= 0 && line.contains('}')) {
          inPreviewBlock = false;
        }
        continue;
      }

      if (trimmed.startsWith('//') ||
          trimmed.startsWith('/*') ||
          trimmed.startsWith('*') ||
          trimmed.startsWith('import ') ||
          trimmed.startsWith('export ') ||
          trimmed.startsWith('part ')) {
        continue;
      }

      if (trimmed.contains("Key('") ||
          trimmed.contains('Key("') ||
          trimmed.contains("ValueKey('") ||
          trimmed.contains('ValueKey("') ||
          trimmed.contains('PageStorageKey') ||
          trimmed.contains("'assets/") ||
          trimmed.contains('"assets/') ||
          trimmed.contains('RegExp(') ||
          trimmed.startsWith("r'") ||
          trimmed.startsWith('r"') ||
          trimmed.startsWith('_report') ||
          trimmed.contains('AppLogger.') ||
          trimmed.contains(".replaceAll('") ||
          trimmed.contains('.replaceAll("') ||
          trimmed.contains(".contains('") ||
          trimmed.contains('.contains("') ||
          (trimmed.contains('DateFormat') && trimmed.contains('tr_TR')) ||
          trimmed.startsWith("durum: '") ||
          trimmed.startsWith('durum: "')) {
        continue;
      }

      final rawMatches = stringLiteralRegex.allMatches(line);
      if (rawMatches.isEmpty) continue;

      final isUiSink = isUiFile && uiSinkRegex.hasMatch(line);
      var lineHasHardcoded = false;

      for (final m in rawMatches) {
        if (m.start > 0 &&
            (line[m.start - 1] == 'r' || line[m.start - 1] == 'R')) {
          continue;
        }
        final literal = m.group(1) ?? m.group(2) ?? '';
        final cleaned = literal
            .replaceAll(r'\n', ' ')
            .replaceAll(r'\t', ' ')
            .replaceAll(interpolationRegex, '')
            .trim();
        if (cleaned.isEmpty || canonicalCodes.contains(cleaned)) continue;
        if (purePunctOrSymbolRegex.hasMatch(cleaned)) continue;

        final hasTurkish = turkishCharRegex.hasMatch(cleaned) ||
            commonTurkishWordsRegex.hasMatch(cleaned);
        final hasAsciiWords =
            isUiSink && RegExp(r'[A-Za-z]{2,}').hasMatch(cleaned);

        if (hasTurkish || hasAsciiWords) {
          lineHasHardcoded = true;
          break;
        }
      }

      if (lineHasHardcoded) {
        matches.add('Line ${i + 1}: $trimmed');
      }
    }

    if (matches.isNotEmpty) {
      if (isUiFile) {
        uiFilesWithHardcoded[entity.path] = matches;
      } else {
        otherFilesWithHardcoded[entity.path] = matches;
      }
    }
  }

  final sortedUi = uiFilesWithHardcoded.entries.toList()
    ..sort((a, b) => b.value.length.compareTo(a.value.length));
  final totalUiLines = sortedUi.fold<int>(0, (s, e) => s + e.value.length);

  print(
    'UI / Presentation Dosyalari: ${uiFilesWithHardcoded.length} ($totalUiLines satir)',
  );
  print(
    'Diger Katmanlar (Data/Domain/Utils): ${otherFilesWithHardcoded.length} dosya',
  );
  for (final e in sortedUi) {
    print('  ${e.key} -> ${e.value.length} satir');
  }

  if (!writeReport) return;

  final buffer = StringBuffer()
    ..writeln('AKILLI L10N DENETIM RAPORU')
    ..writeln(
      'UI Dosyasi Sayisi: ${uiFilesWithHardcoded.length} ($totalUiLines satir)',
    )
    ..writeln('Diger Dosya Sayisi: ${otherFilesWithHardcoded.length}\n')
    ..writeln('=== 1. BOLUM: KULLANICI ARAYUZU (UI / PRESENTATION) ===');
  for (final entry in sortedUi) {
    buffer
      ..writeln('\n${entry.key} (${entry.value.length} oge)')
      ..writeln(entry.value.join('\n'));
  }
  buffer.writeln('\n=== 2. BOLUM: VERI / DOMAIN / UTILS ===');
  final sortedOther = otherFilesWithHardcoded.entries.toList()
    ..sort((a, b) => b.value.length.compareTo(a.value.length));
  for (final entry in sortedOther) {
    buffer
      ..writeln('\n${entry.key} (${entry.value.length} oge)')
      ..writeln(entry.value.join('\n'));
  }
  File('tool/hardcoded_report.txt').writeAsStringSync(buffer.toString());
}
