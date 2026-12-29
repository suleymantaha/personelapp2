import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

class MatrixCopyMoveDayGrid extends StatelessWidget {
  const MatrixCopyMoveDayGrid({
    super.key,
    required this.month,
    required this.daysInMonth,
    required this.lockedSourceDay,
    required this.selectedDays,
    required this.statusByDay,
    required this.busy,
    required this.onToggleDay,
  });

  final DateTime month;
  final int daysInMonth;
  final int? lockedSourceDay;
  final Set<int> selectedDays;
  final Map<int, MatrixDayCell> statusByDay;
  final bool busy;
  final ValueChanged<int> onToggleDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final leadingEmpty = DateTime(month.year, month.month).weekday - 1;
    final cellCount = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;
    final weekdays = [
      l10n.weekdayShortMon,
      l10n.weekdayShortTue,
      l10n.weekdayShortWed,
      l10n.weekdayShortThu,
      l10n.weekdayShortFri,
      l10n.weekdayShortSat,
      l10n.weekdayShortSun,
    ];

    return Column(
      children: [
        Row(
          children: weekdays
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: context.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            mainAxisExtent: 38,
          ),
          itemBuilder: (ctx, i) {
            final day = i - leadingEmpty + 1;
            if (day < 1 || day > daysInMonth) {
              return const SizedBox.shrink();
            }
            final isSource = day == lockedSourceDay;
            final isSelected = selectedDays.contains(day);
            final existing = statusByDay[day];
            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: isSource || busy ? null : () => onToggleDay(day),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.accentOrOlive
                      : (isSource
                          ? context.accentSubtleBg
                          : Theme.of(ctx).colorScheme.surfaceContainerLow),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSource
                        ? context.accentOrOlive
                        : Theme.of(ctx).colorScheme.outlineVariant,
                    width: isSource || isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? context.onAccentOrOlive
                            : Theme.of(ctx).colorScheme.onSurface,
                      ),
                    ),
                    if (existing != null)
                      Text(
                        existing.displayCode,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? context.onAccentOrOlive
                              : Theme.of(ctx).hintColor,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
