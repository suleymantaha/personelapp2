import 'package:material_ui/material_ui.dart';
import 'staged_bulk_import.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'staged_task_team_confirmation.dart';
import 'import_date_consent.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/duplicate_personnel_dialog.dart';
import 'bulk_import_result_sheet.dart';
import 'bulk_import_confirm_section.dart';

class BulkImportSaveHandler {
  static Map<String, List<String>> findDuplicateAssignments(
    List<ParsedActivityBlock> blocks,
  ) {
    final occurrences = <String, List<({int blockIndex, int personIndex})>>{};
    for (final blockEntry in blocks.asMap().entries) {
      for (final personEntry
          in blockEntry.value.personnelList.asMap().entries) {
        final id = personEntry.value.matchedPersonnelId;
        if (id == null) continue;
        final key =
            '${blockEntry.value.parsedDate}:${blockEntry.value.parsedActivityType.trim().toUpperCase()}:$id';
        occurrences.putIfAbsent(key, () => []).add((
          blockIndex: blockEntry.key,
          personIndex: personEntry.key,
        ));
      }
    }

    final result = <String, List<String>>{};
    for (final entries in occurrences.values.where(
      (items) => items.length > 1,
    )) {
      for (final entry in entries) {
        result['${entry.blockIndex}:${entry.personIndex}'] =
            entries.where((other) => other != entry).map((other) {
          final block = blocks[other.blockIndex];
          final time = block.parsedTimeRange?.trim();
          return time == null || time.isEmpty
              ? block.parsedActivityType
              : '${block.parsedActivityType} ($time)';
        }).toList(growable: false);
      }
    }
    return result;
  }

  static ({
    List<ParsedActivityBlock> blocks,
    int removedCount
  }) deduplicateSameDuty(List<ParsedActivityBlock> blocks) =>
      BulkActivityImportPreparer.deduplicateSameDuty(blocks);

  static Future<bool> confirmSavePreflight({
    required BuildContext context,
    required AppDatabase database,
    required UserSessionState? actor,
    required List<ParsedActivityBlock> blocks,
    required List<TimTableData> squads,
    BulkImportPreparation? preparation,
  }) async {
    final prepared = preparation ?? BulkActivityImportPreparer.prepare(blocks);
    if (prepared.duplicates.isNotEmpty) {
      await showDuplicatePersonnelDialog(
        context: context,
        duplicates: prepared.duplicates,
        squads: squads,
      );
      return false;
    }

    if (actor == null) {
      throw StateError(context.l10n.authSessionFailed);
    }

    final learningService = BulkImportLearningService(database);
    final fingerprint = BulkImportLearningService.fingerprint(blocks);
    final existingImport = await learningService.findImport(fingerprint);
    if (existingImport == null) return true;

    final activeCount = await learningService.countActiveAssignments(blocks);
    if (activeCount == 0) {
      return true;
    }

    if (!context.mounted) return false;
    final userChoice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.bulkImportDuplicateListTitle),
        content: Text(
          context.l10n.bulkImportDuplicateWarningContent(
            existingImport.tarihler,
            existingImport.kayitTarihi,
            existingImport.aktaranKullanici,
            activeCount,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.commonCancel.toUpperCase()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.bulkImportCompleteMissingOrReimport),
          ),
        ],
      ),
    );
    return userChoice == true;
  }

  static Future<bool?> saveAllToFaaliyet({
    required BuildContext context,
    required AppDatabase database,
    required ActivityRepository activityRepository,
    required UserSessionState? actor,
    required List<ParsedActivityBlock> blocks,
    required List<TimTableData> squads,
    required bool keepAuditText,
    required String rawText,
    required int deduplicatedPersonnelCount,
    bool skipPreflight = false,
    bool isImageImport = false,
    StagedBulkImport? staged,
    UserSessionState? Function()? currentActor,
    VoidCallback? onCommitted,
  }) async {
    final l10n = context.l10n;
    final preparation = BulkActivityImportPreparer.prepare(blocks,
        isImageImport: isImageImport);
    if (!skipPreflight) {
      final confirmed = await confirmSavePreflight(
        context: context,
        database: database,
        actor: actor,
        blocks: blocks,
        squads: squads,
        preparation: preparation,
      );
      if (!confirmed) return null;
    }

    if (actor == null) {
      throw StateError(l10n.authSessionFailed);
    }
    if (!context.mounted) return null;
    final dateConfirmed = await confirmImportDates(
      context: context,
      dates: blocks.map((block) => block.parsedDate),
    );
    if (!dateConfirmed || !context.mounted) return null;

    final requests = <ActivityCreateRequest>[];
    for (final request in preparation.requests) {
      if (!context.mounted) return null;
      final confirmed = await confirmBulkTaskTeams(
          context: context,
          repository: activityRepository,
          date: request.tarih,
          assignments: request.personnelAssignments,
          actor: actor,
          staged: staged ?? StagedBulkImport());
      if (confirmed == null) return null;
      requests.add(ActivityCreateRequest(
          faaliyetAdi: request.faaliyetAdi,
          tarih: request.tarih,
          olusturanKullanici: request.olusturanKullanici,
          personnelAssignments: confirmed));
    }

    final learningService = BulkImportLearningService(database);
    final review = await activityRepository.previewGuardImport(requests, actor);
    if (review.isNotEmpty) {
      if (!context.mounted) return null;
      final count = review.where((row) => row.movable).length;
      final consent = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
                title: Text(l10n.guardImportReviewTitle),
                content: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(l10n.guardImportReviewCounts(
                      count, review.length - count)),
                  for (final row in review)
                    ListTile(
                        title: Text(l10n.guardImportReviewRow(
                            row.name,
                            BulkImportConfirmSection.displayDate(row.date),
                            row.duty)),
                        subtitle: Text(row.movable
                            ? l10n.guardImportMove
                            : l10n.guardImportSkip)),
                ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: Text(l10n.commonCancel)),
                  FilledButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(l10n.commonConfirmAndSave)),
                ],
              ));
      if (consent != true || !context.mounted) return null;
    }
    final result = await database.transaction(() async {
      final freshActor = currentActor == null ? actor : currentActor();
      if (freshActor != actor) {
        throw StateError(l10n.bulkImportSessionChangedError);
      }
      await StagedBulkImport.requireActor(database, freshActor);
      final ids =
          await (staged ?? StagedBulkImport()).persist(database, actor, blocks);
      final savedBlocks = StagedBulkImport.remapBlocks(blocks, ids);
      final remapped = [
        for (final r in requests)
          ActivityCreateRequest(
              faaliyetAdi: r.faaliyetAdi,
              tarih: r.tarih,
              olusturanKullanici: r.olusturanKullanici,
              personnelAssignments: [
                for (final a in r.personnelAssignments)
                  StagedBulkImport.remapAssignment(a, ids)
              ])
      ];
      late final ActivityBatchCreateResult result;
      try {
        result = await activityRepository.saveReviewedGuardImport(
            remapped, actor, review);
      } on GuardImportChanged {
        throw StateError(l10n.guardImportChanged);
      }
      await learningService.rememberBlockAliases(savedBlocks);
      await learningService.recordImport(
          fingerprint: BulkImportLearningService.fingerprint(savedBlocks),
          blocks: savedBlocks,
          actor: actor.username,
          rawText: keepAuditText ? rawText : null);
      return result;
    });

    if (context.mounted) {
      onCommitted?.call();
      await showBulkImportResult(
        context: context,
        outcomes: result.outcomes,
        addedCount: result.addedAssignmentCount,
        skippedCount:
            result.alreadyAssignedCount + result.skippedAssignmentCount,
        fallbackContext: blocks
            .map((block) => '${block.parsedActivityType} · '
                '${BulkImportConfirmSection.displayDate(block.parsedDate)}')
            .toSet()
            .join(' • '),
      );
      if (!context.mounted) return null;
      final added = result.addedAssignmentCount > 0;
      Navigator.pop(context, added);
      return added;
    }
    return null;
  }
}
