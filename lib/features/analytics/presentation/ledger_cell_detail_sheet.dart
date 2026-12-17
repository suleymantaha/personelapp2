import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';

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
                    _OccurrenceCard(occurrence: occurrences[index]),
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

class _OccurrenceCard extends StatelessWidget {
  const _OccurrenceCard({required this.occurrence});
  final LedgerOccurrence occurrence;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dutyColor = DutyColorPalette.colorFor(occurrence.duty, isDark: isDark);
    final isTeamScale = occurrence.scale == DutyScale.team;
    final people = {
      for (final entry in occurrence.entries) entry.personnelId: entry,
    }.values.toList()
      ..sort((a, b) => a.personnelName.compareTo(b.personnelName));

    return Card(
      key: ValueKey(
        'occurrence-${occurrence.teamId}-${occurrence.activityId}-${occurrence.duty}',
      ),
      margin: const EdgeInsets.only(bottom: 10),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dutyColor,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  occurrence.duty,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isTeamScale
                        ? scheme.primaryContainer
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isTeamScale
                        ? l10n.analyticsScaleBadgeTeam
                        : l10n.analyticsScaleBadgeIndividual,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isTeamScale
                          ? scheme.onPrimaryContainer
                          : scheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (occurrence.activityName.trim().toUpperCase() !=
                occurrence.duty.trim().toUpperCase()) ...[
              const SizedBox(height: 4),
              Text(
                occurrence.activityName,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              l10n.analyticsOccurrenceMeta(
                occurrence.sourceDate,
                people.length,
                occurrence.xDays,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (occurrence.isCarriedFromBeforePeriod) ...[
              const SizedBox(height: 4),
              Text(
                l10n.monthlyMatrixContinuedFromPreviousDay,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const Divider(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in people)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.65,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      p.personnelName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
