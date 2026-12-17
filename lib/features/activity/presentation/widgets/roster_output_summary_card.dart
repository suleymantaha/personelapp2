import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';

class RosterOutputSummaryCard extends StatelessWidget {
  const RosterOutputSummaryCard({
    super.key,
    required this.ready,
    required this.countsLoading,
    required this.todayCount,
    required this.yesterdayCount,
    required this.uniqueCount,
    required this.commonCount,
    required this.cardCount,
    required this.hasSelection,
  });

  final bool ready;
  final bool countsLoading;
  final int todayCount;
  final int yesterdayCount;
  final int uniqueCount;
  final int commonCount;
  final int cardCount;
  final bool hasSelection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cardCount > 0
              ? cs.primary.withValues(alpha: 0.45)
              : cs.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                ready ? '$uniqueCount' : '—',
                key: const Key('roster-total-people'),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.rosterOutputUniquePeopleLabel,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ),
              ArchiveMetricPill(
                label: l10n.rosterOutputCardCount(cardCount),
                color: cardCount > 0 ? cs.primary : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ArchiveMetricPill(
                label:
                    '${l10n.rosterOutputTodayLabel}: ${ready ? l10n.collapsibleSquadPersonCount(todayCount) : '—'}',
              ),
              ArchiveMetricPill(
                label:
                    '${l10n.rosterOutputPreviousDayLabel}: ${ready ? l10n.collapsibleSquadPersonCount(yesterdayCount) : '—'}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ready
                ? !hasSelection
                    ? l10n.rosterOutputCountUpdatesHint
                    : commonCount == 0
                        ? l10n.rosterOutputNoCommonPeople
                        : l10n.rosterOutputCommonPeopleOnce(commonCount)
                : countsLoading
                    ? l10n.rosterOutputCalculatingCounts
                    : l10n.rosterOutputCountsFailed,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
