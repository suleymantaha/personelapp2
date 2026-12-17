import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../../domain/period_duty_ledger.dart';
import '../../domain/team_analytics.dart';

class LedgerOccurrenceCard extends StatelessWidget {
  const LedgerOccurrenceCard({super.key, required this.occurrence});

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
      ..sort(
        (a, b) => compareAnalyticsPersonnelOrder(
          idA: a.personnelId,
          nameA: a.personnelName,
          rankA: a.rank,
          sortOrderA: a.sortOrder,
          idB: b.personnelId,
          nameB: b.personnelName,
          rankB: b.rank,
          sortOrderB: b.sortOrder,
        ),
      );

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            LayoutBuilder(
              builder: (context, constraints) {
                final scaled = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
                final twoCols = !scaled && constraints.maxWidth >= 560;
                const gap = 8.0;
                final tileWidth = twoCols
                    ? (constraints.maxWidth - gap) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < people.length; i++)
                      SizedBox(
                        key: ValueKey(
                          'occ-person-${occurrence.activityId}-${people[i].personnelId}',
                        ),
                        width: tileWidth,
                        child: _AlignedPersonRow(
                          sequence: i + 1,
                          entry: people[i],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AlignedPersonRow extends StatelessWidget {
  const _AlignedPersonRow({required this.sequence, required this.entry});

  final int sequence;
  final AnalyticsEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasRank = entry.rank.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$sequence.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (hasRank) ...[
            SizedBox(
              width: 78,
              child: Text(
                entry.rank.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              entry.personnelName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
