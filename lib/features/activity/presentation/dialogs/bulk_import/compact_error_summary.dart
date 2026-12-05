import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_problem_wizard.dart';

class CompactErrorSummary extends StatelessWidget {
  const CompactErrorSummary({
    required this.problemCount,
    required this.warningCount,
    required this.parseIssues,
    required this.isExpanded,
    required this.onToggle,
    required this.totalIssues,
    required this.currentIndex,
    this.problemLocations = const [],
    this.onStartWizard,
    this.onConfirmAllSuggestions,
    this.onSelectIssue,
    super.key,
  });

  final int problemCount;
  final int warningCount;
  final List<BulkParseIssue> parseIssues;
  final List<ProblemLocation> problemLocations;
  final bool isExpanded;
  final VoidCallback onToggle;
  final int totalIssues;
  final int currentIndex;
  final VoidCallback? onStartWizard;
  final VoidCallback? onConfirmAllSuggestions;
  final void Function(int index)? onSelectIssue;

  @override
  Widget build(BuildContext context) {
    final criticalLocs = problemLocations.where((l) => l.isCritical).toList();
    final warningLocs = problemLocations.where((l) => !l.isCritical).toList();

    final blockingIssues = parseIssues.where((i) => i.isBlocking).toList();
    final criticalCount = problemLocations.isNotEmpty
        ? criticalLocs.length
        : (blockingIssues.length + problemCount);
    final reviewWarningCount =
        problemLocations.isNotEmpty ? warningLocs.length : warningCount;

    final hasCritical = criticalCount > 0;
    final hasReviewWarnings = reviewWarningCount > 0;

    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData icon;
    String title;
    String subtitle;

    if (hasCritical) {
      bgColor = context.rejectedBgColor;
      borderColor = context.rejectedBorderColor.withValues(alpha: 0.5);
      textColor = context.rejectedColor;
      icon = Icons.error_rounded;
      title = context.l10n.bulkImportConfirmCannotSave;
      subtitle = hasReviewWarnings
          ? '${context.l10n.bulkImportCriticalErrorsCount(criticalCount)} • ${context.l10n.bulkImportReviewItemsSubtitle(reviewWarningCount)}'
          : context.l10n.bulkImportCriticalErrorsCount(criticalCount);
    } else if (hasReviewWarnings) {
      bgColor = context.pendingColor.withValues(alpha: 0.12);
      borderColor = context.pendingColor.withValues(alpha: 0.4);
      textColor = context.warningColor;
      icon = Icons.warning_amber_rounded;
      title = context.l10n.bulkImportPendingReviewItemsTitle;
      subtitle = context.l10n.bulkImportReviewItemsSubtitle(reviewWarningCount);
    } else {
      bgColor = context.approvedColor.withValues(alpha: 0.12);
      borderColor = context.approvedColor.withValues(alpha: 0.4);
      textColor = context.approvedColor;
      icon = Icons.task_alt_rounded;
      title = context.l10n.bulkImportAllChecksPassed;
      subtitle = context.l10n.bulkImportReadyToSaveSubtitle;
    }

    final displayTotal =
        totalIssues > 0 ? totalIssues : (criticalCount + reviewWarningCount);
    final displayIndex = currentIndex < 0
        ? 1
        : (displayTotal > 0 ? (currentIndex % displayTotal) + 1 : 1);

    final allDisplayItems = <_SummaryItem>[];
    for (final issue in parseIssues) {
      final lineText =
          issue.lineNumber > 0 ? context.l10n.bulkImportLinePrefix(issue.lineNumber) : '';
      allDisplayItems.add(
        _SummaryItem(
          text: '$lineText${issue.localizedMessage(context.l10n)}',
          isCritical: issue.isBlocking,
        ),
      );
    }
    for (final loc in problemLocations) {
      allDisplayItems.add(
        _SummaryItem(
          text: loc.description,
          isCritical: loc.isCritical,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              onToggle();
              if (onStartWizard != null) {
                onStartWizard!();
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, color: textColor, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.85),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasCritical || hasReviewWarnings)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: textColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$displayIndex/$displayTotal',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (onConfirmAllSuggestions != null) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const Key('bulk-confirm-all-suggestions'),
                      onPressed: onConfirmAllSuggestions,
                      icon: const Icon(Icons.done_all_rounded, size: 14),
                      label: Text(
                        context.l10n.bulkImportConfirmAllAction,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.approvedColor,
                        foregroundColor:
                            context.onStatusColor(context.approvedColor),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: textColor,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: allDisplayItems.isNotEmpty
                  ? ListView.separated(
                      shrinkWrap: true,
                      itemCount: allDisplayItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 10),
                      itemBuilder: (context, index) {
                        final item = allDisplayItems[index];
                        final isCurrentlyFocused = currentIndex >= 0 &&
                            index == (currentIndex % allDisplayItems.length);
                        final itemTextColor = item.isCritical
                            ? context.rejectedColor
                            : context.warningColor;
                        return InkWell(
                          onTap: onSelectIssue != null
                              ? () => onSelectIssue!(index)
                              : null,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isCurrentlyFocused
                                      ? Icons.arrow_right_rounded
                                      : Icons.circle,
                                  size: isCurrentlyFocused ? 18 : 6,
                                  color: itemTextColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.text,
                                    style: TextStyle(
                                      color: itemTextColor,
                                      fontSize: 12,
                                      fontWeight: isCurrentlyFocused
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : Text(
                      context.l10n.bulkImportEmptySummaryHint,
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
            ),
        ],
      ),
    );
  }
}

class _SummaryItem {
  const _SummaryItem({required this.text, required this.isCritical});
  final String text;
  final bool isCritical;
}
