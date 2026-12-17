import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'roster_share_mime.dart';
import 'package:path_provider/path_provider.dart';

/// Keep each handoff immutable, including the basename copied by share_plus.
Future<XFile> createRosterShareFile(String fileName, List<int> bytes) async {
  final root = await getTemporaryDirectory();
  final directory = await root.createTemp('roster_export_');
  final token = directory.uri.pathSegments.where((s) => s.isNotEmpty).last;
  final dot = fileName.lastIndexOf('.');
  final uniqueName = dot < 0
      ? '${fileName}_$token'
      : '${fileName.substring(0, dot)}_$token${fileName.substring(dot)}';
  // Do not delete on share completion: viewers may still be reading the file.
  final file = await File('${directory.path}/$uniqueName')
      .writeAsBytes(bytes, flush: true);
  return XFile(file.path, mimeType: rosterMimeType(fileName));
}

Future<XFile> saveRosterToDevice(String fileName, List<int> bytes) async {
  final safeName = fileName.split(RegExp(r'[/\\]')).last;
  Directory? preferredDir;
  try {
    if (Platform.isAndroid) {
      final download = Directory('/storage/emulated/0/Download');
      if (download.existsSync()) {
        preferredDir = download;
      }
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final userHome =
          Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
      if (userHome != null && userHome.isNotEmpty) {
        preferredDir = Directory('$userHome/Downloads');
      }
    }
  } catch (_) {
    preferredDir = null;
  }

  if (preferredDir != null) {
    try {
      if (!preferredDir.existsSync()) {
        await preferredDir.create(recursive: true);
      }
      final file = File('${preferredDir.path}/$safeName');
      await file.writeAsBytes(bytes, flush: true);
      return XFile(file.path, mimeType: rosterMimeType(safeName));
    } catch (_) {
      // Fall through to application documents directory (e.g. Android 10+ Scoped Storage).
    }
  }

  final fallbackDir = await getApplicationDocumentsDirectory();
  if (!fallbackDir.existsSync()) {
    await fallbackDir.create(recursive: true);
  }
  final file = File('${fallbackDir.path}/$safeName');
  await file.writeAsBytes(bytes, flush: true);
  return XFile(file.path, mimeType: rosterMimeType(safeName));
}
