import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar.dart';

class MonthlyMatrixMobileView extends StatelessWidget {
  const MonthlyMatrixMobileView({
    super.key,
    required this.groupedPersonnel,
    required this.squadNames,
    required this.personnelList,
    required this.matrixData,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.session,
    required this.onOpenTeamCalendar,
    required this.onTapCell,
  });

  final Map<int?, List<PersonelTableData>> groupedPersonnel;
  final Map<int, String> squadNames;
  final List<PersonelTableData> personnelList;
  final Map<int, Map<int, MatrixDayCell>> matrixData;
  final DateTime selectedMonth;
  final int daysInMonth;
  final UserSessionState? session;
  final void Function(int teamId, String teamName) onOpenTeamCalendar;
  final void Function(
    PersonelTableData person,
    int day,
    MatrixDayCell? cell,
    Map<int, MatrixDayCell> statusByDay,
  ) onTapCell;

  @override
  Widget build(BuildContext context) {
    final personnelIndexById = <int, int>{
      for (var i = 0; i < personnelList.length; i++) personnelList[i].id: i,
    };

    return ListView(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.compactPagePadding,
      ),
      children: groupedPersonnel.entries.map((group) {
        final teamId = group.key;
        final teamName = teamId == null
            ? context.l10n.matrixUnassignedTeam
            : (squadNames[teamId] ?? context.l10n.matrixUnknownTeam);
        final members = group.value;

        return AppCard(
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            key: ValueKey('matrix-team-$teamId'),
            initiallyExpanded: false,
            minTileHeight: 76,
            tilePadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            collapsedBackgroundColor: context.accentSubtleBg,
            backgroundColor: context.accentSubtleBg,
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(
              Icons.groups_rounded,
              color: context.accentOrOlive,
            ),
            title: Text(
              teamName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              context.l10n.matrixPersonnelCount(members.length),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (teamId != null)
                  IconButton(
                    icon: Icon(
                      Icons.calendar_month_outlined,
                      color: context.accentOrOlive,
                    ),
                    tooltip: context.l10n.matrixTeamDutyCalendar,
                    onPressed: () => onOpenTeamCalendar(teamId, teamName),
                  ),
                const Icon(Icons.expand_more_rounded),
              ],
            ),
            children: members.map((p) {
              final personnelIndex = personnelIndexById[p.id] ?? 0;
              final pStatusMap = matrixData[p.id] ?? const {};
              final dutyCount = pStatusMap.values
                  .where((s) => s.displayCode == MatrixCellCode.duty)
                  .length;

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  key: ValueKey('personnel-${p.id}'),
                  minTileHeight: 70,
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  childrenPadding: EdgeInsets.zero,
                  shape: Border(
                    left: BorderSide(
                      color: context.accentOrOlive,
                      width: 4,
                    ),
                  ),
                  collapsedShape: const Border(),
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: context.accentOrOlive,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${personnelIndex + 1}',
                      style: TextStyle(
                        color: context.onAccentOrOlive,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  title: Text(
                    p.adSoyad,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.rutbe,
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: dutyCount > 0
                              ? context.accentSubtleBg
                              : context.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          context.l10n.matrixDaysCount(dutyCount),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: dutyCount > 0
                                ? context.accentOrOlive
                                : context.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(color: context.cardBorderColor),
                          MatrixInteractiveCalendar(
                            key: ValueKey(
                              'matrix-cal-${p.id}-${selectedMonth.year}-${selectedMonth.month}',
                            ),
                            person: p,
                            selectedMonth: selectedMonth,
                            daysInMonth: daysInMonth,
                            statusByDay: pStatusMap,
                            session: session,
                            onTapDay: (day, cell) =>
                                onTapCell(p, day, cell, pStatusMap),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
