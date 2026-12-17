import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/presentation/widgets/roster_selected_cards.dart';

Future<String?> pickRosterOutputDate(
  BuildContext context,
  String currentDate,
) async {
  final day = DateFormat('yyyy-MM-dd').parseStrict(currentDate);
  final picked = await showDatePicker(
    context: context,
    initialDate: day,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  if (picked == null) return null;
  return DateFormat('yyyy-MM-dd').format(picked);
}

class RosterOutputDateHeader extends StatelessWidget {
  const RosterOutputDateHeader({
    super.key,
    required this.date,
    required this.working,
    required this.onPickDate,
  });

  final String date;
  final bool working;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.rosterOutputSelectedDateHeader,
            style: const TextStyle(fontSize: 11, letterSpacing: 1.1),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 176),
          child: OutlinedButton.icon(
            key: const Key('roster-date'),
            onPressed: working ? null : onPickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 16),
            label: Text(
              DateFormat(
                MediaQuery.sizeOf(context).width < 360
                    ? 'dd.MM.yyyy'
                    : 'd MMMM yyyy',
                'tr',
              ).format(DateFormat('yyyy-MM-dd').parseStrict(date)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class RosterOutputErrorBanner extends StatelessWidget {
  const RosterOutputErrorBanner({
    super.key,
    required this.error,
    required this.working,
    required this.onReload,
  });

  final String error;
  final bool working;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        TextButton(
          onPressed: working ? null : onReload,
          child: Text(context.l10n.rosterReload),
        ),
      ],
    );
  }
}

class RosterOutputPreviewBar extends StatelessWidget {
  const RosterOutputPreviewBar({
    super.key,
    required this.enabled,
    required this.working,
    required this.countsReady,
    required this.uniqueCount,
    required this.cardCount,
    required this.onPressed,
  });

  final bool enabled;
  final bool working;
  final bool countsReady;
  final int uniqueCount;
  final int cardCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          key: const Key('roster-preview'),
          onPressed: enabled ? onPressed : null,
          icon: const Icon(Icons.preview_outlined),
          label: Text(
            working
                ? context.l10n.rosterPreparing
                : countsReady
                    ? context.l10n.rosterOutputPreviewWithPeople(uniqueCount)
                    : context.l10n.rosterPreviewWithCount(cardCount),
          ),
        ),
      ),
    );
  }
}

class RosterOutputSortSection extends StatelessWidget {
  const RosterOutputSortSection({
    super.key,
    required this.hasSelection,
    required this.showOrder,
    required this.working,
    required this.currentCards,
    required this.previousCards,
    required this.onToggleOrder,
    required this.onRemove,
    required this.onReorderCurrent,
    required this.onReorderPrevious,
  });

  final bool hasSelection;
  final bool showOrder;
  final bool working;
  final List<GunlukFaaliyetTableData> currentCards;
  final List<GunlukFaaliyetTableData> previousCards;
  final VoidCallback onToggleOrder;
  final ValueChanged<int> onRemove;
  final void Function(int oldIndex, int newIndex) onReorderCurrent;
  final void Function(int oldIndex, int newIndex) onReorderPrevious;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.rosterOutputSelectCardsTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              key: const Key('roster-sort'),
              onPressed: hasSelection ? onToggleOrder : null,
              child: Text(
                showOrder
                    ? context.l10n.rosterOutputCloseSorting
                    : MediaQuery.sizeOf(context).width < 360
                        ? context.l10n.rosterOutputSortShort
                        : context.l10n.rosterOutputSortSelected,
              ),
            ),
          ],
        ),
        if (showOrder) ...[
          Text(
            context.l10n.rosterReorderHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          RosterSelectedCards(
            title: context.l10n.rosterSameDayOutputOrder,
            cards: currentCards,
            startNumber: 1,
            onRemove: onRemove,
            onReorder: onReorderCurrent,
            enabled: !working,
          ),
          RosterSelectedCards(
            title: context.l10n.rosterPreviousDayOutputOrder,
            cards: previousCards,
            startNumber: currentCards.length + 1,
            onRemove: onRemove,
            onReorder: onReorderPrevious,
            enabled: !working,
          ),
        ],
      ],
    );
  }
}
