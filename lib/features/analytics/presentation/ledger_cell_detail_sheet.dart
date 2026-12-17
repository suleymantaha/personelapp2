import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import 'widgets/ledger_occurrence_card.dart';

Future<void> showLedgerCellDetailSheet(
  BuildContext context, {
  required String title,
  required List<LedgerOccurrence> occurrences,
  int? totalXDays,
  String? explanation,
}) {
  final uniquePeople = <int>{
    for (final occ in occurrences)
      for (final e in occ.entries) e.personnelId,
  }.length;
  final computedX =
      totalXDays ?? occurrences.fold<int>(0, (sum, o) => sum + o.xDays);
  final inPeriodSefer =
      occurrences.where((o) => !o.isCarriedFromBeforePeriod).length;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      key: const ValueKey('ledger-cell-detail-sheet'),
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (context, controller) {
        final l10n = context.l10n;
        final theme = Theme.of(context);
        return CustomScrollView(
          controller: controller,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.commonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.analyticsCellSheetStats(
                        '$computedX',
                        inPeriodSefer == 0 ? occurrences.length : inPeriodSefer,
                        uniquePeople,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (explanation != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        explanation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: occurrences.length,
                itemBuilder: (context, index) =>
                    LedgerOccurrenceCard(occurrence: occurrences[index]),
              ),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> showUnknownEntriesSheet(
  BuildContext context,
  TeamAnalytics data,
) {
  final l10n = context.l10n;
  final synthetic = TeamAnalytics(
    filter: data.filter,
    entries: data.unknownEntries,
  );
  final ledger = PeriodDutyLedger.fromAnalytics(synthetic);
  return showLedgerCellDetailSheet(
    context,
    title: l10n.analyticsUnknownTeamsDetailTitle,
    occurrences: ledger.occurrences,
    totalXDays: ledger.totalXDays,
    explanation: l10n.analyticsUnknownTeamsDetailExplanation,
  );
}
