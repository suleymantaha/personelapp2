import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_desktop_team_card.dart';

class MonthlyMatrixDesktopView extends StatelessWidget {
  const MonthlyMatrixDesktopView({
    super.key,
    required this.groupedPersonnel,
    required this.squadNames,
    required this.matrixData,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.expandedTeamIds,
    required this.onToggleTeam,
    required this.onOpenTeamCalendar,
    required this.onTapCell,
  });

  final Map<int?, List<PersonelTableData>> groupedPersonnel;
  final Map<int, String> squadNames;
  final Map<int, Map<int, MatrixDayCell>> matrixData;
  final DateTime selectedMonth;
  final int daysInMonth;
  final Set<int?> expandedTeamIds;
  final ValueChanged<int?> onToggleTeam;
  final void Function(int teamId, String teamName) onOpenTeamCalendar;
  final void Function(
    PersonelTableData person,
    int day,
    MatrixDayCell? cell,
    Map<int, MatrixDayCell> statusByDay,
  ) onTapCell;

  @override
  Widget build(BuildContext context) {
    return ResponsiveCenter(
      maxWidth: 1400,
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.compactPagePadding),
        children: groupedPersonnel.entries.map((group) {
          final teamId = group.key;
          final teamName = teamId == null
              ? context.l10n.matrixUnassignedTeam
              : (squadNames[teamId] ?? context.l10n.matrixUnknownTeam);

          return MatrixDesktopTeamCard(
            teamId: teamId,
            teamName: teamName,
            members: group.value,
            matrixData: matrixData,
            selectedMonth: selectedMonth,
            daysInMonth: daysInMonth,
            isExpanded: expandedTeamIds.contains(teamId),
            onToggleExpand: () => onToggleTeam(teamId),
            onOpenTeamCalendar: teamId == null
                ? null
                : () => onOpenTeamCalendar(teamId, teamName),
            onTapCell: onTapCell,
          );
        }).toList(),
      ),
    );
  }
}
