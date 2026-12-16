import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';

class MonthlyBatchDayEditSheet extends StatefulWidget {
  const MonthlyBatchDayEditSheet({
    super.key,
    required this.plan,
    this.showPreviousSection = true,
  });

  final MonthlyBatchDayPlan plan;
  final bool showPreviousSection;

  @override
  State<MonthlyBatchDayEditSheet> createState() =>
      _MonthlyBatchDayEditSheetState();
}

class _MonthlyBatchDayEditSheetState extends State<MonthlyBatchDayEditSheet> {
  late final Set<int> _currentIds = widget.plan.selectedCurrentIds.toSet();
  late final Set<int> _previousIds = widget.plan.selectedPreviousIds.toSet();

  Widget _section(
    String title,
    List<GunlukFaaliyetTableData> cards,
    Set<int> selected,
  ) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.monthlyBatchEditNoCardsInSection,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          for (final card in cards)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: selected.contains(card.id),
              title: Text(card.faaliyetAdi),
              subtitle: Text(
                l10n.collapsibleSquadPersonCount(
                  widget.plan.cardPeople[card.id]?.length ?? 0,
                ),
              ),
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    selected.add(card.id);
                  } else {
                    selected.remove(card.id);
                  }
                });
              },
            ),
      ],
    );
  }

  void _apply() {
    final orderedCurrent = [
      for (final c in widget.plan.currentCards)
        if (_currentIds.contains(c.id)) c.id,
    ];
    final orderedPrevious = [
      for (final c in widget.plan.previousCards)
        if (_previousIds.contains(c.id)) c.id,
    ];
    Navigator.of(context).pop(
      widget.plan.copyWith(
        selectedCurrentIds: orderedCurrent,
        selectedPreviousIds: orderedPrevious,
        isCustomized: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formattedDate =
        DateFormat('d MMMM yyyy', 'tr').format(DateTime.parse(widget.plan.date));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.monthlyBatchEditDayTitle(formattedDate),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(
                      l10n.monthlyBatchEditTodaySection,
                      widget.plan.currentCards,
                      _currentIds,
                    ),
                    if (widget.showPreviousSection) ...[
                      const Divider(),
                      _section(
                        l10n.monthlyBatchEditPreviousSection,
                        widget.plan.previousCards,
                        _previousIds,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _apply,
              child: Text(l10n.commonApply),
            ),
          ],
        ),
      ),
    );
  }
}
