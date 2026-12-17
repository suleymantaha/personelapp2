import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_file_lengths.dart' as checker;

void main() {
  group('check_file_lengths classification', () {
    test('exempts generated and non-dart files', () {
      expect(checker.isExemptPath('lib/core/database/database.g.dart'), isTrue);
      expect(
        checker.isExemptPath('lib/l10n/generated/app_localizations.dart'),
        isTrue,
      );
      expect(checker.isExemptPath('lib/foo/bar.freezed.dart'), isTrue);
      expect(checker.isExemptPath('lib/foo/bar.txt'), isTrue);
      expect(
        checker.isExemptPath('lib/features/activity/presentation/a_screen.dart'),
        isFalse,
      );
    });

    test('assigns layer rules by path and suffix', () {
      expect(
        checker.classifyLibFile(
          'lib/features/activity/presentation/widgets/card.dart',
        ),
        checker.kWidgetRule,
      );
      expect(
        checker.classifyLibFile(
          'lib/features/activity/presentation/activity_archive_screen.dart',
        ),
        checker.kScreenViewDialogRule,
      );
      expect(
        checker.classifyLibFile(
          'lib/features/activity/presentation/dialogs/bulk_import_dialog.dart',
        ),
        checker.kScreenViewDialogRule,
      );
      expect(
        checker.classifyLibFile(
          'lib/features/personnel/data/personnel_repository.dart',
        ),
        checker.kDataServiceRule,
      );
      expect(
        checker.classifyLibFile('lib/core/services/app_backup_service.dart'),
        checker.kDataServiceRule,
      );
      expect(
        checker.classifyLibFile('lib/features/activity/domain/parser.dart'),
        checker.kDomainCoreRule,
      );
    });
  });

  group('check_file_lengths ratchet behavior', () {
    late Directory tempDir;
    late File baselineFile;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('file_length_test_');
      baselineFile = File(
        '${tempDir.path}${Platform.pathSeparator}baseline.json',
      );
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    void writeLines(String relPath, int count) {
      final file = File('${tempDir.path}${Platform.pathSeparator}$relPath');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(List.filled(count, '// line').join('\n'));
    }

    test('fails when a new file exceeds hard limit and passes once baselined', () {
      writeLines('lib/features/demo/presentation/widgets/big_card.dart', 260);

      final failCode = checker.runCheck(
        rootDir: tempDir,
        baselineFile: baselineFile,
        updateBaseline: false,
        strict: false,
      );
      expect(failCode, 1);

      final updateCode = checker.runCheck(
        rootDir: tempDir,
        baselineFile: baselineFile,
        updateBaseline: true,
        strict: false,
      );
      expect(updateCode, 0);

      final passCode = checker.runCheck(
        rootDir: tempDir,
        baselineFile: baselineFile,
        updateBaseline: false,
        strict: false,
      );
      expect(passCode, 0);

      // Growing past baseline must fail.
      writeLines('lib/features/demo/presentation/widgets/big_card.dart', 261);
      final grewCode = checker.runCheck(
        rootDir: tempDir,
        baselineFile: baselineFile,
        updateBaseline: false,
        strict: false,
      );
      expect(grewCode, 1);

      // Strict mode ignores baseline even when file is back to baseline size.
      writeLines('lib/features/demo/presentation/widgets/big_card.dart', 260);
      final strictCode = checker.runCheck(
        rootDir: tempDir,
        baselineFile: baselineFile,
        updateBaseline: false,
        strict: true,
      );
      expect(strictCode, 1);
    });
  });
}
