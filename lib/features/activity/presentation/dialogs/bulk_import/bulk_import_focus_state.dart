import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_issue_sync.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_problem_wizard.dart';

enum BulkPreviewFilter { problems, all, ready }

class BulkImportFocusState {
  BulkPreviewFilter previewFilter = BulkPreviewFilter.all;
  bool parseIssuesExpanded = false;
  int activeIssueFocusIndex = -1;
  BulkIssueFocus? focusedIssue;
  final Map<int, GlobalKey> cardKeys = <int, GlobalKey>{};
  final Map<String, GlobalKey> personKeys = <String, GlobalKey>{};

  bool get isProblemsFilter => previewFilter == BulkPreviewFilter.problems;
  bool get isReadyFilter => previewFilter == BulkPreviewFilter.ready;

  void clearKeys() {
    cardKeys.clear();
    personKeys.clear();
  }

  void setFilter(
    BulkPreviewFilter filter, {
    required List<BulkParseIssue> issues,
  }) {
    clearKeys();
    previewFilter = filter;
    focusedIssue = null;
    activeIssueFocusIndex = -1;
    if (filter == BulkPreviewFilter.problems &&
        issues.any((issue) => issue.isBlocking)) {
      parseIssuesExpanded = true;
    }
  }

  void clearFocusAndExpandIssues() {
    activeIssueFocusIndex = -1;
    focusedIssue = null;
    parseIssuesExpanded = true;
  }

  void resetFocus() {
    focusedIssue = null;
    activeIssueFocusIndex = -1;
  }

  ProblemLocation focusAt(List<ProblemLocation> locations, int index) {
    final target = locations[index];
    clearKeys();
    previewFilter = BulkPreviewFilter.problems;
    parseIssuesExpanded = true;
    activeIssueFocusIndex = index;
    focusedIssue = target.toFocus();
    return target;
  }

  int resolveCurrentIndex(int length) =>
      activeIssueFocusIndex < 0 ? 0 : activeIssueFocusIndex % length;

  int resolveNextIndex(int length) =>
      activeIssueFocusIndex < 0 || activeIssueFocusIndex >= length
          ? 0
          : (activeIssueFocusIndex + 1) % length;

  int resolvePreviousIndex(int length) =>
      activeIssueFocusIndex < 0 || activeIssueFocusIndex >= length
          ? length - 1
          : (activeIssueFocusIndex - 1 + length) % length;

  void syncAfterMutation({
    required List<ParsedActivityBlock> blocks,
    required List<ProblemLocation> locations,
    required Object? blockIdentity,
    required int? personOrder,
  }) {
    final focus = focusedIssue;
    if (focus == null) return;
    final result = syncBulkImportIssueFocus(
      currentFocus: focus,
      blocks: blocks,
      locations: locations,
      blockIdentity: blockIdentity,
      personOrder: personOrder,
    );
    focusedIssue = result.focusedIssue;
    activeIssueFocusIndex = result.activeIndex;
    if (result.shouldResetFilterToAll && isProblemsFilter) {
      previewFilter = BulkPreviewFilter.all;
    }
  }
}
