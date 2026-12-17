import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';

class RosterOutputDayTabs extends StatelessWidget {
  const RosterOutputDayTabs({
    super.key,
    required this.todayDateLabel,
    required this.previousDateLabel,
    required this.todaySelectedCount,
    required this.previousSelectedCount,
    required this.showPreviousDay,
    required this.onSelectToday,
    required this.onSelectPrevious,
  });

  final String todayDateLabel;
  final String previousDateLabel;
  final int todaySelectedCount;
  final int previousSelectedCount;
  final bool showPreviousDay;
  final VoidCallback onSelectToday;
  final VoidCallback onSelectPrevious;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _dayTab(
            context,
            tabKey: 'roster-today-tab',
            label: context.l10n.rosterOutputTodayLabel,
            date: todayDateLabel,
            count: todaySelectedCount,
            selected: !showPreviousDay,
            onTap: onSelectToday,
          ),
          _dayTab(
            context,
            tabKey: 'roster-previous-tab',
            label: context.l10n.rosterOutputPreviousDayLabel,
            date: previousDateLabel,
            count: previousSelectedCount,
            selected: showPreviousDay,
            onTap: onSelectPrevious,
          ),
        ],
      ),
    );
  }

  Widget _dayTab(
    BuildContext context, {
    required String tabKey,
    required String label,
    required String date,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      Expanded(
        child: Material(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : VisualPalette.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: Key(tabKey),
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
              child: Column(
                children: [
                  Text(
                    '$label · $date',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
                  ),
                  Text(
                    context.l10n.rosterOutputSelectedCardCount(count),
                    style: TextStyle(
                      fontSize: 10,
                      color: selected
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class RosterOutputCardTile extends StatelessWidget {
  const RosterOutputCardTile({
    super.key,
    required this.card,
    required this.selected,
    required this.prefix,
    required this.personCount,
    required this.onTap,
  });

  final GunlukFaaliyetTableData card;
  final bool selected;
  final String prefix;
  final int? personCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DutyAccentCard(
      key: ValueKey(
        selected ? 'selected-card-${card.id}' : '$prefix-activity-${card.id}',
      ),
      dutyName: card.faaliyetAdi,
      selected: selected,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color:
                  selected ? colors.primary : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              selected ? Icons.check_rounded : Icons.add_rounded,
              size: 20,
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.faaliyetAdi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  selected
                      ? context.l10n.rosterOutputAddedToOutput
                      : context.l10n.rosterOutputTapToAdd,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: selected ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ArchiveMetricPill(
            label: personCount != null
                ? context.l10n.collapsibleSquadPersonCount(personCount!)
                : '—',
            color: selected ? colors.primary : null,
          ),
        ],
      ),
    );
  }
}
