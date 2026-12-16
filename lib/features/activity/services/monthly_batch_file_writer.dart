import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_share_file.dart';
import 'package:share_plus/share_plus.dart';

class MonthlyBatchFileWriter {
  const MonthlyBatchFileWriter._();

  static bool get supportsDirectoryPicker =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// Saves each generated daily file individually into a target folder.
  /// On desktop, opens a directory picker; on mobile, writes into
  /// Downloads (or app documents) under a dedicated month subfolder.
  /// Returns the target directory path, or null if user cancelled.
  static Future<String?> saveIndividualFilesToFolder({
    required String yearMonth,
    required List<MonthlyBatchGeneratedFile> files,
    String? pickerConfirmLabel,
    String? folderName,
  }) async {
    if (files.isEmpty || kIsWeb) return null;
    final subFolder = folderName ?? 'Birlesik_Cikti_$yearMonth';

    Directory targetDir;
    if (supportsDirectoryPicker) {
      final selected = await getDirectoryPath(
        confirmButtonText: pickerConfirmLabel,
      );
      if (selected == null || selected.trim().isEmpty) return null;
      targetDir = Directory(p.join(selected, subFolder));
    } else {
      final base = await _defaultMobileDirectory();
      targetDir = Directory(p.join(base.path, subFolder));
    }

    if (!targetDir.existsSync()) {
      await targetDir.create(recursive: true);
    }
    for (final file in files) {
      final outFile = File(p.join(targetDir.path, file.fileName));
      await outFile.writeAsBytes(file.bytes, flush: true);
    }
    return targetDir.path;
  }

  /// Shares multiple generated files directly in a single OS share sheet.
  static Future<void> shareMultipleFiles({
    required List<MonthlyBatchGeneratedFile> files,
    required String shareText,
  }) async {
    if (files.isEmpty) return;
    final shareFiles = [
      for (final file in files)
        await createRosterShareFile(file.fileName, file.bytes),
    ];
    await SharePlus.instance.share(
      ShareParams(
        files: shareFiles,
        text: shareText,
      ),
    );
  }

  /// Saves a single combined workbook file directly to device Downloads/folder.
  static Future<String?> saveSingleFileToDevice({
    required String fileName,
    required List<int> bytes,
  }) async {
    if (bytes.isEmpty) return null;
    final saved = await saveRosterToDevice(fileName, bytes);
    return saved.path;
  }

  /// Shares a single combined workbook file via OS share sheet.
  static Future<void> shareSingleFile({
    required String fileName,
    required List<int> bytes,
    required String shareText,
  }) async {
    final shareFile = await createRosterShareFile(fileName, bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [shareFile],
        text: shareText,
      ),
    );
  }

  /// Packages all daily files into one ZIP archive and opens OS share sheet.
  static Future<String> shareAsZip({
    required String yearMonth,
    required List<MonthlyBatchGeneratedFile> files,
    required String shareText,
  }) async {
    final zipBytes = MonthlyBatchRosterExporter.buildZipBytes(files);
    final zipName = '${yearMonth}_Birlesik_Listeler.zip';
    final shareFile = await createRosterShareFile(zipName, zipBytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [shareFile],
        text: shareText,
      ),
    );
    return zipName;
  }

  static Future<Directory> _defaultMobileDirectory() async {
    try {
      if (Platform.isAndroid) {
        final download = Directory('/storage/emulated/0/Download');
        if (download.existsSync()) return download;
      }
    } catch (_) {
      // Fallback to application documents directory below.
    }
    return getApplicationDocumentsDirectory();
  }
}
