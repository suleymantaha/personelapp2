import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_calendar_day_tile.dart';

class MatrixInteractiveCalendarGrid extends StatelessWidget {
  const MatrixInteractiveCalendarGrid({
    super.key,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.statusByDay,
    required this.batchMode,
    required this.isRemoveMode,
    required this.canDrag,
    required this.canRemove,
    required this.selectedDays,
    required this.draggingDay,
    required this.onTapDay,
    required this.onDropFromDay,
    required this.onDragStateChanged,
    required this.onDropToRemove,
  });

  final DateTime selectedMonth;
  final int daysInMonth;
  final Map<int, MatrixDayCell> statusByDay;
  final bool batchMode;
  final bool isRemoveMode;
  final bool canDrag;
  final bool canRemove;
  final Set<int> selectedDays;
  final int? draggingDay;
  final void Function(int day, MatrixDayCell? cell) onTapDay;
  final void Function(int sourceDay, int targetDay) onDropFromDay;
  final ValueChanged<int?> onDragStateChanged;
  final ValueChanged<int> onDropToRemove;

  String _shortDutyCode(String duty) {
    final abbr = DutyAbbreviationMapper.getAbbreviation(duty).trim();
    if (abbr.isNotEmpty && abbr.length <= 4) return abbr;
    final clean = duty.trim();
    return clean.length <= 4 ? clean : clean.substring(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final weekdayLabels = List.generate(
      7,
      (i) => DateFormat.E('tr_TR').format(DateTime(2024, 1, 1 + i)),
    );
    final leadingEmpty =
        DateTime(selectedMonth.year, selectedMonth.month).weekday - 1;
    final cellCount = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;
    final draggingRemovable = draggingDay != null &&
        (statusByDay[draggingDay!]?.hasRemovableAssignment ?? false);
    final now = DateTime.now();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellExtent = (constraints.maxWidth - 36) / 7;
        return Column(
          key: const ValueKey('monthly-calendar-grid'),
          children: [
            Row(
              children: weekdayLabels
                  .map(
                    (l) => Expanded(
                      child: Center(
                        child: Text(
                          l,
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
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cellCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                mainAxisExtent: cellExtent.clamp(34, 46),
              ),
              itemBuilder: (context, index) {
                final day = index - leadingEmpty + 1;
                if (day < 1 || day > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final cell = statusByDay[day];
                final label = cell == null
                    ? MatrixCellCode.empty
                    : (cell.displayCode == MatrixCellCode.duty &&
                            cell.entries.isNotEmpty
                        ? _shortDutyCode(cell.entries.first.duty)
                        : cell.displayCode);
                final isToday = now.year == selectedMonth.year &&
                    now.month == selectedMonth.month &&
                    now.day == day;
                return MatrixCalendarDayTile(
                  day: day,
                  cell: cell,
                  isToday: isToday,
                  statusKey: MatrixDayCell.statusColorKey(cell),
                  label: label,
                  semanticsLabel: context.l10n.matrixDayNumber(
                    day,
                    cell != null ? ', $label' : context.l10n.matrixEmpty,
                  ),
                  batchMode: batchMode,
                  isSelected: selectedDays.contains(day),
                  isRemoveMode: isRemoveMode,
                  canDrag: canDrag,
                  onTap: () => onTapDay(day, cell),
                  onDropFromDay: (srcDay) => onDropFromDay(srcDay, day),
                  onDragStateChanged: onDragStateChanged,
                );
              },
            ),
            if (canRemove && draggingRemovable)
              _DropRemoveZone(onAccept: onDropToRemove),
          ],
        );
      },
    );
  }
}

class _DropRemoveZone extends StatelessWidget {
  const _DropRemoveZone({required this.onAccept});

  final ValueChanged<int> onAccept;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: DragTarget<int>(
        onAcceptWithDetails: (d) => onAccept(d.data),
        builder: (ctx, cand, _) {
          final cs = Theme.of(ctx).colorScheme;
          final active = cand.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color:
                  active ? cs.error : cs.errorContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.error, width: active ? 2 : 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: active ? cs.onError : cs.error,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.matrixCalendarDropToRemove,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? cs.onError : cs.error,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
