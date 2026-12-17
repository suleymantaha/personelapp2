// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

class LayerRule {
  const LayerRule({
    required this.name,
    required this.softLimit,
    required this.hardLimit,
  });

  final String name;
  final int softLimit;
  final int hardLimit;
}

const LayerRule kWidgetRule = LayerRule(
  name: 'widget',
  softLimit: 200,
  hardLimit: 250,
);

const LayerRule kDomainCoreRule = LayerRule(
  name: 'domain_core',
  softLimit: 200,
  hardLimit: 300,
);

const LayerRule kScreenViewDialogRule = LayerRule(
  name: 'screen_view_dialog',
  softLimit: 250,
  hardLimit: 350,
);

const LayerRule kDataServiceRule = LayerRule(
  name: 'data_service',
  softLimit: 300,
  hardLimit: 400,
);

const int kTestAdvisoryLimit = 500;

final RegExp _screenViewDialogFileRegex = RegExp(
  r'_(screen|view|page|tab|dialog|sheet)\.dart$',
);

bool isExemptPath(String normalizedPath) {
  if (!normalizedPath.endsWith('.dart')) return true;
  if (normalizedPath.contains('.dart_tool/') ||
      normalizedPath.startsWith('build/') ||
      normalizedPath.contains('/generated/')) {
    return true;
  }
  return normalizedPath.endsWith('.g.dart') ||
      normalizedPath.endsWith('.freezed.dart') ||
      normalizedPath.endsWith('.mocks.dart') ||
      normalizedPath.endsWith('.gr.dart');
}

LayerRule classifyLibFile(String normalizedPath) {
  if (normalizedPath.contains('/data/') ||
      normalizedPath.contains('/database/') ||
      normalizedPath.contains('/services/')) {
    return kDataServiceRule;
  }
  if (normalizedPath.contains('/presentation/')) {
    if (_screenViewDialogFileRegex.hasMatch(normalizedPath)) {
      return kScreenViewDialogRule;
    }
    return kWidgetRule;
  }
  if (normalizedPath.contains('/widgets/')) {
    return kWidgetRule;
  }
  return kDomainCoreRule;
}

int countFileLines(File file) {
  final content = file.readAsStringSync();
  if (content.isEmpty) return 0;
  final lines = const LineSplitter().convert(content);
  return lines.length;
}

Map<String, int> loadBaseline(File baselineFile) {
  if (!baselineFile.existsSync()) return <String, int>{};
  final raw = jsonDecode(baselineFile.readAsStringSync());
  if (raw is! Map<String, dynamic>) return <String, int>{};
  final files = raw['files'];
  if (files is! Map<String, dynamic>) return <String, int>{};
  final result = <String, int>{};
  for (final entry in files.entries) {
    final value = entry.value;
    if (value is int) {
      result[entry.key] = value;
    }
  }
  return result;
}

void writeBaseline(File baselineFile, Map<String, int> entries) {
  final sortedKeys = entries.keys.toList()..sort();
  final sortedMap = <String, int>{
    for (final key in sortedKeys) key: entries[key]!,
  };
  final payload = <String, Object>{
    'version': 1,
    'description':
        'Ratchet baseline for lib/ files currently above layer hard limits. '
        'Files listed here must not grow; remove them once refactored.',
    'files': sortedMap,
  };
  baselineFile.parent.createSync(recursive: true);
  final encoder = const JsonEncoder.withIndent('  ');
  baselineFile.writeAsStringSync('${encoder.convert(payload)}\n');
}

String _normalizeRelativePath(String rootPath, String fullPath) {
  var rel = fullPath.substring(rootPath.length).replaceAll('\\', '/');
  while (rel.startsWith('/')) {
    rel = rel.substring(1);
  }
  return rel;
}

int runCheck({
  required Directory rootDir,
  required File baselineFile,
  required bool updateBaseline,
  required bool strict,
}) {
  final rootPath = rootDir.absolute.path;
  final libDir = Directory('${rootDir.path}${Platform.pathSeparator}lib');
  if (!libDir.existsSync()) {
    stderr.writeln('lib/ directory not found under $rootPath');
    return 2;
  }

  final currentOverHard = <String, int>{};
  final currentRules = <String, LayerRule>{};
  final softWarnings = <String>[];
  var scannedLibCount = 0;

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = _normalizeRelativePath(rootPath, entity.absolute.path);
    if (isExemptPath(rel)) continue;
    scannedLibCount++;
    final rule = classifyLibFile(rel);
    final lines = countFileLines(entity);
    currentRules[rel] = rule;
    if (lines > rule.hardLimit) {
      currentOverHard[rel] = lines;
    } else if (lines > rule.softLimit) {
      softWarnings.add(
        '$rel ($lines > soft ${rule.softLimit}, ${rule.name})',
      );
    }
  }

  if (updateBaseline) {
    writeBaseline(baselineFile, currentOverHard);
    print(
      'Updated ${baselineFile.path} with ${currentOverHard.length} baseline '
      'entries (scanned $scannedLibCount lib/ files).',
    );
    return 0;
  }

  final baseline = strict ? <String, int>{} : loadBaseline(baselineFile);
  final violations = <String>[];
  final improved = <String>[];
  final resolved = <String>[];

  final overHardKeys = currentOverHard.keys.toList()..sort();
  for (final path in overHardKeys) {
    final lines = currentOverHard[path]!;
    final rule = currentRules[path]!;
    final baselineLimit = baseline[path];
    if (baselineLimit == null) {
      violations.add(
        'NEW OVER LIMIT: $path has $lines lines '
        '(hard limit ${rule.hardLimit} for ${rule.name})',
      );
    } else if (lines > baselineLimit) {
      violations.add(
        'GREW PAST BASELINE: $path grew from $baselineLimit to $lines lines '
        '(hard limit ${rule.hardLimit} for ${rule.name})',
      );
    } else if (lines < baselineLimit) {
      improved.add(
        'IMPROVED: $path shrank from $baselineLimit to $lines lines',
      );
    }
  }

  for (final entry in baseline.entries) {
    if (!currentOverHard.containsKey(entry.key)) {
      resolved.add('RESOLVED: ${entry.key} (was ${entry.value} lines)');
    }
  }

  final testAdvisory = <String>[];
  final testDir = Directory('${rootDir.path}${Platform.pathSeparator}test');
  if (testDir.existsSync()) {
    for (final entity in testDir.listSync(recursive: true)) {
      if (entity is! File) continue;
      final rel = _normalizeRelativePath(rootPath, entity.absolute.path);
      if (isExemptPath(rel)) continue;
      final lines = countFileLines(entity);
      if (lines > kTestAdvisoryLimit) {
        testAdvisory.add('$rel ($lines lines)');
      }
    }
  }

  print(
    'File length check: scanned $scannedLibCount lib/ files | '
    'over hard limit: ${currentOverHard.length} | '
    'soft warnings: ${softWarnings.length} | '
    'test >$kTestAdvisoryLimit advisory: ${testAdvisory.length}',
  );

  if (resolved.isNotEmpty) {
    print('Resolved baseline entries (${resolved.length}):');
    for (final item in resolved) {
      print('  $item');
    }
  }
  if (improved.isNotEmpty) {
    print('Shrunk baseline entries (${improved.length}):');
    for (final item in improved) {
      print('  $item');
    }
  }
  if (resolved.isNotEmpty || improved.isNotEmpty) {
    print('Tip: run `dart run tool/check_file_lengths.dart --update-baseline`.');
  }

  if (violations.isNotEmpty) {
    stderr.writeln('File length violations (${violations.length}):');
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    return 1;
  }

  print('PASS: 0 file length violations.');
  return 0;
}

void main(List<String> args) {
  var updateBaseline = false;
  var strict = false;
  var rootPath = Directory.current.path;
  String? baselinePath;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--update-baseline') {
      updateBaseline = true;
    } else if (arg == '--strict') {
      strict = true;
    } else if (arg == '--root' && i + 1 < args.length) {
      rootPath = args[++i];
    } else if (arg == '--baseline' && i + 1 < args.length) {
      baselinePath = args[++i];
    } else if (arg == '--help' || arg == '-h') {
      print(
        'Usage: dart run tool/check_file_lengths.dart '
        '[--update-baseline] [--strict] [--root <dir>] [--baseline <file>]',
      );
      return;
    }
  }

  final rootDir = Directory(rootPath);
  final baselineFile = File(
    baselinePath ??
        '${rootDir.path}${Platform.pathSeparator}tool'
            '${Platform.pathSeparator}file_length_baseline.json',
  );

  final code = runCheck(
    rootDir: rootDir,
    baselineFile: baselineFile,
    updateBaseline: updateBaseline,
    strict: strict,
  );
  exitCode = code;
}
