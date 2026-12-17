import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_problem_wizard.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

/// Returns a new block list with the personnel match at [blockIdx]/[personIdx]
/// marked as reviewed and confirmed, or null if not matched.
List<ParsedActivityBlock>? confirmBulkImportPersonnelSuggestion(
  List<ParsedActivityBlock> blocks,
  int blockIdx,
  int personIdx,
) {
  final block = blocks[blockIdx];
  final item = block.personnelList[personIdx];
  if (!item.isMatched || item.matchedPersonnelId == null) return null;
  final updatedList = List<ParsedPersonnelItem>.from(block.personnelList);
  updatedList[personIdx] = item.copyWith(
    matchConfidence: 1.0,
    teamMismatch: false,
    reviewConfirmed: true,
  );
  final nextBlocks = List<ParsedActivityBlock>.from(blocks);
  nextBlocks[blockIdx] = block.copyWith(personnelList: updatedList);
  return nextBlocks;
}

class BulkIssueFocusSyncResult {
  const BulkIssueFocusSyncResult({
    required this.focusedIssue,
    required this.activeIndex,
    required this.shouldResetFilterToAll,
  });

  final BulkIssueFocus? focusedIssue;
  final int activeIndex;
  final bool shouldResetFilterToAll;
}

BulkIssueFocusSyncResult syncBulkImportIssueFocus({
  required BulkIssueFocus currentFocus,
  required List<ParsedActivityBlock> blocks,
  required List<ProblemLocation> locations,
  required Object? blockIdentity,
  required int? personOrder,
}) {
  final index = locations.indexWhere((location) {
    final block = blocks[location.blockIndex];
    if (!identical(block.identity, blockIdentity)) return false;
    if (currentFocus.isCard) return location.personIndex == null;
    final personIndex = location.personIndex;
    return personIndex != null &&
        block.personnelList[personIndex].stableOrder == personOrder;
  });
  if (index < 0) {
    return BulkIssueFocusSyncResult(
      focusedIssue: null,
      activeIndex: -1,
      shouldResetFilterToAll: locations.isEmpty,
    );
  }
  final location = locations[index];
  final updatedFocus = currentFocus.blockIndex != location.blockIndex ||
          currentFocus.personIndex != location.personIndex ||
          currentFocus.isCritical != location.isCritical
      ? location.toFocus()
      : currentFocus;
  return BulkIssueFocusSyncResult(
    focusedIssue: updatedFocus,
    activeIndex: index,
    shouldResetFilterToAll: false,
  );
}

/// Synchronizes preserved source-text parse issues with the live editable
/// [blocks], removing resolved issues and adding current structural/matching
/// issues.
List<BulkParseIssue> syncBulkImportParseIssues({
  required List<BulkParseIssue> sourceParseIssues,
  required List<ParsedActivityBlock> blocks,
  required AppLocalizations l10n,
}) {
  final newIssues = sourceParseIssues.where((issue) {
    if (issue.code == 'no_blocks' || issue.code == 'empty_input') {
      return blocks.isEmpty;
    }
    if (issue.code == 'unknown_rank') {
      return !blocks.any(
        (block) => block.personnelList.any(
          (person) =>
              person.sourceLineNumber == issue.lineNumber &&
              person.isMatched &&
              (person.matchedRutbe?.trim().isNotEmpty ?? false),
        ),
      );
    }
    return true;
  }).toList();

  for (var i = 0; i < blocks.length; i++) {
    final block = blocks[i];
    final blockNum = i + 1;

    if (block.personnelList.isEmpty) {
      newIssues.add(
        BulkParseIssue(
          lineNumber: i + 1,
          rawLine: block.rawTitle,
          code: 'empty_block',
          message: l10n.bulkImportIssueEmptyBlock(blockNum),
          severity: BulkParseIssueSeverity.error,
        ),
      );
    }

    if (block.parsedDate.trim().isEmpty) {
      newIssues.add(
        BulkParseIssue(
          lineNumber: i + 1,
          rawLine: block.rawTitle,
          code: 'missing_date',
          message: l10n.bulkImportIssueMissingDate(blockNum),
          severity: BulkParseIssueSeverity.error,
        ),
      );
    }

    if (block.parsedTimName.trim().isEmpty) {
      newIssues.add(
        BulkParseIssue(
          lineNumber: i + 1,
          rawLine: block.rawTitle,
          code: 'unknown_team',
          message: l10n.bulkImportIssueUnknownTeam(blockNum),
          severity: BulkParseIssueSeverity.warning,
        ),
      );
    }

    if (block.parsedActivityType.trim().isEmpty) {
      newIssues.add(
        BulkParseIssue(
          lineNumber: i + 1,
          rawLine: block.rawTitle,
          code: 'unknown_activity',
          message: l10n.bulkImportIssueUnknownActivity(blockNum),
          severity: BulkParseIssueSeverity.warning,
        ),
      );
    }

    for (var pIdx = 0; pIdx < block.personnelList.length; pIdx++) {
      final p = block.personnelList[pIdx];
      if (!p.isMatched) {
        newIssues.add(
          BulkParseIssue(
            lineNumber: p.sourceLineNumber ?? (i + 1),
            rawLine: '${p.rawRank} ${p.rawName}',
            code: 'unmatched_personnel',
            message: l10n.bulkImportIssueUnmatchedPersonnel(
              p.rawRank,
              p.rawName,
            ),
            severity: BulkParseIssueSeverity.error,
          ),
        );
      }
    }
  }

  return newIssues;
}
