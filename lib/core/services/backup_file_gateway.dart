import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class BackupFileGateway {
  Future<bool> saveBackup(String contents, {Rect? shareOrigin});

  Future<String?> openBackup();
}

class DeviceBackupFileGateway implements BackupFileGateway {
  static const MethodChannel _androidFiles = MethodChannel(
    'nizam/backup_files',
  );
  AppLocalizations get _l10n => lookupAppLocalizations(const Locale('tr'));
  XTypeGroup get _backupType => XTypeGroup(
        label: _l10n.backupFileTypeLabel,
        extensions: const <String>['nizam', 'json'],
        mimeTypes: const <String>['application/json'],
      );

  @override
  Future<bool> saveBackup(String contents, {Rect? shareOrigin}) async {
    final filename = _filename();
    if (kIsWeb) {
      final file = XFile.fromData(Uint8List.fromList(utf8.encode(contents)),
          mimeType: 'application/json', name: filename);
      await file.saveTo(filename);
      // Browser APIs confirm download initiation, not the eventual disk write.
      return true;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return await _androidFiles.invokeMethod<bool>('saveBackup', {
            'name': filename,
            'mimeType': 'application/json',
            'bytes': Uint8List.fromList(utf8.encode(contents)),
          }) ??
          false;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final directory = await getTemporaryDirectory();
      final file = XFile.fromData(
        utf8.encode(contents),
        mimeType: 'application/json',
        name: filename,
        path: '${directory.path}/$filename',
      );
      await file.saveTo(file.path);
      final result = await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[file],
          subject: _l10n.backupShareSubject,
          text: _l10n.backupShareText,
          sharePositionOrigin: shareOrigin,
        ),
      );
      return result.status != ShareResultStatus.dismissed;
    }

    final location = await getSaveLocation(
      suggestedName: filename,
      acceptedTypeGroups: <XTypeGroup>[_backupType],
      confirmButtonText: _l10n.backupConfirmSaveButton,
    );
    if (location == null) return false;
    final file = XFile.fromData(
      utf8.encode(contents),
      mimeType: 'application/json',
      name: filename,
    );
    await file.saveTo(location.path);
    return true;
  }

  @override
  Future<String?> openBackup() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return await _androidFiles.invokeMethod<String>('openBackup');
    }
    final file = await openFile(
      acceptedTypeGroups: <XTypeGroup>[_backupType],
      confirmButtonText: _l10n.backupConfirmPickButton,
    );
    return file?.readAsString();
  }

  String _filename() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return 'Nizam_Yedek_${now.year}-${two(now.month)}-${two(now.day)}_'
        '${two(now.hour)}-${two(now.minute)}.nizam';
  }
}
