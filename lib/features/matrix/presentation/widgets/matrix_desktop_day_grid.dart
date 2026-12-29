import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

const _desktopDayCellWidth = 44.0;
const _desktopRowHeight = 44.0;

class MatrixDesktopDayGrid extends StatelessWidget {
  const MatrixDesktopDayGrid({
    super.key,
    required this.members,
    required this.matrixData,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.onTapCell,
  });

  final List<PersonelTableData> members;
  final Map<int, Map<int, MatrixDayCell>> matrixData;
  final DateTime selectedMonth;
  final int daysInMonth;
  final void Function(
    PersonelTableData person,
    int day,
    MatrixDayCell? cell,
    Map<int, MatrixDayCell> statusByDay,
  ) onTapCell;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth =
        now.year == selectedMonth.year && now.month == selectedMonth.month;

    return Expanded(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: daysInMonth * _desktopDayCellWidth,
          child: Column(
            children: [
              SizedBox(
                height: _desktopRowHeight,
                child: Row(
                  children: List.generate(daysInMonth, (dIdx) {
                    final dayNum = dIdx + 1;
                    final isTodayHeader = isCurrentMonth && now.day == dayNum;

                    return SizedBox(
                      width: _desktopDayCellWidth,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.dayHeaderBg(isToday: isTodayHeader),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$dayNum',
                          style: TextStyle(
                            color: context.dayHeaderTextColor(
                              isToday: isTodayHeader,
                            ),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              ...members.map((p) {
                final pStatusMap = matrixData[p.id] ?? const {};

                return SizedBox(
                  height: _desktopRowHeight,
                  child: Row(
                    children: List.generate(daysInMonth, (dIndex) {
                      final day = dIndex + 1;
                      final cell = pStatusMap[day];
                      final status = MatrixDayCell.statusColorKey(cell);
                      final bgColor = context.getStatusBgColor(status);
                      final textColor = context.getStatusTextColor(status);
                      final label = cell?.displayCode ?? MatrixCellCode.empty;
                      final isToday = isCurrentMonth && now.day == day;
                      final cellDesc =
                          '${p.adSoyad}, $day.${selectedMonth.month}.${selectedMonth.year}, '
                          '${cell == null ? context.l10n.matrixEmpty : cell.entries.map((e) => e.duty).join(" / ")}';

                      return SizedBox(
                        width: _desktopDayCellWidth,
                        child: Semantics(
                          button: true,
                          label: cellDesc,
                          child: Tooltip(
                            message: cellDesc,
                            child: Material(
                              color: VisualPalette.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () =>
                                    onTapCell(p, day, cell, pStatusMap),
                                child: Container(
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: context.cellBorderColor(
                                        isToday: isToday,
                                      ),
                                      width: isToday ? 2.0 : 1.2,
                                    ),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Text(
                                        label,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: textColor,
                                        ),
                                      ),
                                      if (cell?.hasConflict == true &&
                                          cell!.entries.length > 1)
                                        Positioned(
                                          top: 3,
                                          right: 3,
                                          child: Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: context.rejectedColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
