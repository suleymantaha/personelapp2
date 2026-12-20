import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_timeline_card.dart';

class TemgundrapWeekStrip extends StatelessWidget {
  const TemgundrapWeekStrip({
    required this.selectedDate,
    required this.documentDates,
    required this.onSelectDate,
    super.key,
  });

  final DateTime selectedDate;
  final Set<String> documentDates;
  final ValueChanged<DateTime> onSelectDate;

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final anchor = DateUtils.dateOnly(selectedDate);
    final days = [for (var offset = -3; offset <= 3; offset++) anchor.add(Duration(days: offset))];
    final dayFormat = DateFormat('E', 'tr_TR');

    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: _WeekDayPill(
              day: day,
              label: dayFormat.format(day).replaceAll('.', ''),
              isSelected: DateUtils.isSameDay(day, anchor),
              hasDoc: documentDates.contains(dateKey(day)),
              onTap: () => onSelectDate(day),
            ),
          ),
      ],
    );
  }
}

class _WeekDayPill extends StatelessWidget {
  const _WeekDayPill({
    required this.day,
    required this.label,
    required this.isSelected,
    required this.hasDoc,
    required this.onTap,
  });

  final DateTime day;
  final String label;
  final bool isSelected;
  final bool hasDoc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isSelected ? context.onAccentOrOlive : context.textPrimary;
    final muted = isSelected ? context.onAccentOrOlive.withValues(alpha: 0.85) : context.textSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? context.accentOrOlive : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: muted),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: fg),
            ),
            const SizedBox(height: 3),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasDoc
                    ? (isSelected ? context.onAccentOrOlive : context.approvedColor)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TemgundrapSummaryBento extends StatelessWidget {
  const TemgundrapSummaryBento({required this.documents, super.key});

  final List<TemgundrapDocument> documents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    var ops = 0;
    var force = 0;
    var vehicles = 0;
    var conflicts = 0;
    for (final doc in documents) {
      ops += doc.operations.length;
      for (final op in doc.operations) {
        force += op.strength.total;
        vehicles += op.vehicles.length;
      }
      conflicts += TemgundrapConflictChecker.checkAll(doc.operations).length;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: Row(
            children: [
              _MiniKpiTile(label: l10n.temgundrapSummaryOperations, value: '$ops'),
              const SizedBox(width: 6),
              _MiniKpiTile(label: l10n.temgundrapSummaryForce, value: '$force'),
              const SizedBox(width: 6),
              _MiniKpiTile(label: l10n.temgundrapSummaryVehicles, value: '$vehicles'),
              const SizedBox(width: 6),
              _MiniKpiTile(
                label: l10n.temgundrapSummaryConflicts,
                value: '$conflicts',
                highlightColor: conflicts > 0 ? context.warningColor : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniKpiTile extends StatelessWidget {
  const _MiniKpiTile({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlightColor ?? context.cardBorderColor;
    final valueColor = highlightColor ?? context.textPrimary;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: context.textSecondary),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: valueColor),
            ),
          ],
        ),
      ),
    );
  }
}

class TemgundrapMiniTimelineBars extends StatelessWidget {
  const TemgundrapMiniTimelineBars({required this.operations, super.key});

  final List<TemgundrapOperation> operations;

  @override
  Widget build(BuildContext context) {
    final shown = operations.take(4).toList(growable: false);
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final op in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final span = TemgundrapTimelineCard.spanFor(op);
                final w = constraints.maxWidth;
                return Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: (span.leftFactor * w).clamp(0.0, w),
                        width: (span.widthFactor * w).clamp(12.0, w),
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.accentOrOlive,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
