import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Removes stale `roster_export_*` temporary folders older than 24 hours.
Future<void> cleanOldWatchExports() async {
  if (kIsWeb) return;
  try {
    final dir = await getTemporaryDirectory();
    if (!dir.existsSync()) return;
    final now = DateTime.now();
    for (final entity in dir.listSync()) {
      if (entity is! Directory) continue;
      final name = entity.uri.pathSegments
          .where((segment) => segment.isNotEmpty)
          .lastOrNull;
      if (name == null || !name.startsWith('roster_export_')) continue;
      try {
        final files =
            entity.listSync(recursive: true).whereType<File>().toList();
        var newestModified = files.isEmpty
            ? entity.statSync().modified
            : files.first.statSync().modified;
        for (final file in files.skip(1)) {
          final modified = file.statSync().modified;
          if (modified.isAfter(newestModified)) newestModified = modified;
        }
        if (now.difference(newestModified).inDays >= 1) {
          await entity.delete(recursive: true);
        }
      } on Exception catch (error) {
        debugPrint('Watch export temp cleanup skipped: $error');
      }
    }
  } on Exception catch (error) {
    debugPrint('Watch export temp directory scan failed: $error');
  }
}
