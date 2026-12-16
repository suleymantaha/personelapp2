import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_file_writer.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';

/// Runs the unchanged `DailyBatchRosterService` export logic and delivers the
/// resulting files via `MonthlyBatchFileWriter`.
class DailyBatchExportRunner {
  const DailyBatchExportRunner._();

  static Future<void> run({
    required BuildContext context,
    required AppDatabase db,
    required List<ArchiveRangeGroupPlan> rangePlans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    required bool rankOrdered,
    required String startDate,
    required String endDate,
    required int? authorizedTeamId,
    required int? selectedSquadId,
    required bool share,
  }) async {
    final l10n = context.l10n;
    final activeGroups =
        rangePlans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (activeGroups.isEmpty) {
      AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
      return;
    }

    final service = DailyBatchRosterService(db);
    final List<MonthlyBatchGeneratedFile> files;
    if (format == MonthlyBatchExportFormat.excelMultiSheet) {
      files = await service.generateRangeMultiSheetWorkbooks(
        rangePlans: rangePlans,
        signers: signers,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
    } else {
      final result = await service.generateRangeSeparateFiles(
        rangePlans: rangePlans,
        format: format,
        signers: signers,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      files = result.files;
    }

    if (!context.mounted) return;
    await _deliverFiles(
      context: context,
      files: files,
      startDate: startDate,
      endDate: endDate,
      share: share,
    );
  }

  static Future<void> _deliverFiles({
    required BuildContext context,
    required List<MonthlyBatchGeneratedFile> files,
    required String startDate,
    required String endDate,
    required bool share,
  }) async {
    final l10n = context.l10n;
    final isSingleDay = startDate == endDate;
    final rangeTag = isSingleDay ? startDate : '${startDate}_$endDate';
    final rangeDisplay = isSingleDay ? startDate : '$startDate - $endDate';
    if (files.isEmpty) {
      AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
      return;
    }

    if (share) {
      if (files.length == 1) {
        await MonthlyBatchFileWriter.shareSingleFile(
          fileName: files.single.fileName,
          bytes: files.single.bytes,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, 1),
        );
      } else if (files.length <= 8) {
        await MonthlyBatchFileWriter.shareMultipleFiles(
          files: files,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, files.length),
        );
      } else {
        await MonthlyBatchFileWriter.shareAsZip(
          yearMonth: rangeTag,
          files: files,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, files.length),
        );
      }
      return;
    }

    if (files.length == 1) {
      final path = await MonthlyBatchFileWriter.saveSingleFileToDevice(
        fileName: files.single.fileName,
        bytes: files.single.bytes,
      );
      if (context.mounted && path != null) {
        AppNotifications.success(l10n.monthlyBatchSingleFileSavedSuccess(path));
      }
      return;
    }

    final dirPath = await MonthlyBatchFileWriter.saveIndividualFilesToFolder(
      yearMonth: rangeTag,
      folderName: 'Faaliyet_Ciktilari_$rangeTag',
      files: files,
      pickerConfirmLabel: l10n.monthlyBatchPickFolderButton,
    );
    if (context.mounted && dirPath != null) {
      AppNotifications.success(
        l10n.dailyBatchFilesSavedSuccess(files.length, dirPath),
      );
    }
  }

  static bool get canSaveToDevice => !kIsWeb;
}
