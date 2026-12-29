import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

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
    final days = [
      for (var offset = -3; offset <= 3; offset++)
        DateTime(anchor.year, anchor.month, anchor.day + offset),
    ];
    final dayFormat = DateFormat.localeExists('tr_TR')
        ? DateFormat('E', 'tr_TR')
        : DateFormat('E');

    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: _WeekDayPill(
              day: day,
              label: dayFormat.format(day).replaceAll('.', ''),
              isSelected: DateUtils.isSameDay(day, anchor),
              isToday: DateUtils.isSameDay(day, DateTime.now()),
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
    required this.isToday,
    required this.hasDoc,
    required this.onTap,
  });

  final DateTime day;
  final String label;
  final bool isSelected;
  final bool isToday;
  final bool hasDoc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fg = isSelected ? scheme.onPrimary : context.textPrimary;
    final muted = isSelected
        ? scheme.onPrimary.withValues(alpha: 0.85)
        : context.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: isSelected
            ? scheme.primary
            : (isToday ? scheme.primaryContainer.withValues(alpha: 0.55) : Colors.transparent),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: muted),
                ),
                const SizedBox(height: 1),
                Text(
                  '${day.day}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasDoc
                        ? (isSelected ? scheme.onPrimary : context.approvedColor)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kompakt tek satır özet şeridi — 4 ağır KPI kutusu yerine göz yormayan metin özeti.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, 2, AppSpacing.xs, AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.temgundrapDocumentStatsLine(ops, force, vehicles),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
          ),
          if (conflicts > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: context.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: context.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.temgundrapConflictChipShort(conflicts),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.colorScheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
