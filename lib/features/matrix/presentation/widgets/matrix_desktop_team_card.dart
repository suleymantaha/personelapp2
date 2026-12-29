import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_desktop_day_grid.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_desktop_personnel_column.dart';

class MatrixDesktopTeamCard extends StatelessWidget {
  const MatrixDesktopTeamCard({
    super.key,
    required this.teamId,
    required this.teamName,
    required this.members,
    required this.matrixData,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onOpenTeamCalendar,
    required this.onTapCell,
  });

  final int? teamId;
  final String teamName;
  final List<PersonelTableData> members;
  final Map<int, Map<int, MatrixDayCell>> matrixData;
  final DateTime selectedMonth;
  final int daysInMonth;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback? onOpenTeamCalendar;
  final void Function(
    PersonelTableData person,
    int day,
    MatrixDayCell? cell,
    Map<int, MatrixDayCell> statusByDay,
  ) onTapCell;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.cardBorderColor),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpand,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: context.accentOrOlive),
              child: Row(
                children: [
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    color: context.onAccentOrOlive,
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.groups_rounded,
                    color: context.onAccentOrOlive,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    teamName,
                    style: TextStyle(
                      color: context.onAccentOrOlive,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.onAccentOrOlive.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      context.l10n.matrixPersonnelCount(members.length),
                      style: TextStyle(
                        color: context.onAccentOrOlive,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (teamId != null && onOpenTeamCalendar != null)
                    ElevatedButton.icon(
                      onPressed: onOpenTeamCalendar,
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        size: 16,
                      ),
                      label: Text(context.l10n.matrixTeamDutyCalendar),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.onAccentOrOlive,
                        foregroundColor: context.accentOrOlive,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MatrixDesktopPersonnelColumn(
                  members: members,
                  matrixData: matrixData,
                ),
                MatrixDesktopDayGrid(
                  members: members,
                  matrixData: matrixData,
                  selectedMonth: selectedMonth,
                  daysInMonth: daysInMonth,
                  onTapCell: onTapCell,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
