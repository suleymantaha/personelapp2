import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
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

  int get _selectedCardCount => _currentIds.length + _previousIds.length;

  int get _selectedUniquePeople => {
        for (final id in _currentIds) ...?widget.plan.cardPeople[id],
        for (final id in _previousIds) ...?widget.plan.cardPeople[id],
      }.length;

  Widget _section(
    String title,
    List<GunlukFaaliyetTableData> cards,
    Set<int> selected,
  ) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final allSelected =
        cards.isNotEmpty && cards.every((c) => selected.contains(c.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ),
            const SizedBox(width: 6),
            ArchiveMetricPill(label: '${cards.length}'),
            const SizedBox(width: 4),
            if (cards.isNotEmpty)
              TextButton(
                onPressed: () => setState(() {
                  if (allSelected) {
                    selected.clear();
                  } else {
                    selected
                      ..clear()
                      ..addAll(cards.map((c) => c.id));
                  }
                }),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text(
                  allSelected ? l10n.archiveClearSelection : l10n.archiveSelectAll,
                ),
              ),
          ],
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
            _buildCardRow(card, selected, cs, dark),
      ],
    );
  }

  Widget _buildCardRow(
    GunlukFaaliyetTableData card,
    Set<int> selected,
    ColorScheme cs,
    bool dark,
  ) {
    final l10n = context.l10n;
    final isSelected = selected.contains(card.id);
    final dutyColor = DutyColorPalette.colorFor(card.faaliyetAdi, isDark: dark);
    final people = widget.plan.cardPeople[card.id]?.length ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: isSelected
            ? cs.primaryContainer.withValues(alpha: dark ? 0.55 : 0.45)
            : cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? cs.primary : cs.outlineVariant,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          dense: true,
          contentPadding: const EdgeInsets.only(left: 12, right: 6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          value: isSelected,
          title: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: dutyColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  card.faaliyetAdi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              ArchiveMetricPill(
                label: l10n.collapsibleSquadPersonCount(people),
                color: isSelected ? cs.primary : null,
              ),
            ],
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
      ),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NizamSheetHeader(
              title: l10n.monthlyBatchEditDayTitle(formattedDate),
              summaryPill: l10n.archiveCardPickerSelectedSummary(
                _selectedCardCount,
                _selectedUniquePeople,
              ),
              onClose: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 14),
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
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1),
                      ),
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
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: _selectedCardCount == 0
                        ? null
                        : () => setState(() {
                              _currentIds.clear();
                              _previousIds.clear();
                            }),
                    child: Text(l10n.archiveClearSelection),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 4,
                  child: FilledButton(
                    onPressed: _apply,
                    child: Text(
                      _selectedCardCount > 0
                          ? '${l10n.commonApply} ($_selectedCardCount)'
                          : l10n.commonApply,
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
