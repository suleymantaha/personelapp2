import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import 'package:personelapp2/features/personnel/domain/personnel_display_order.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';
import 'widgets/personnel_x_duty_legend_bar.dart';
import 'widgets/personnel_x_person_card.dart';

class PersonnelXView extends StatelessWidget {
  const PersonnelXView({
    super.key,
    required this.summary,
    this.personnel = const [],
    this.squads = const [],
    this.showMatrixButton = true,
  });

  final AnalyticsExecutiveSummary summary;
  final Iterable<PersonelTableData> personnel;
  final Iterable<TimTableData> squads;
  final bool showMatrixButton;

  Future<void> _openTeamCalendar(
    BuildContext context,
    int teamId,
    String teamName,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final session = container.read(userSessionProvider);
      if (session?.isAdmin != true) {
        final team = session == null
            ? null
            : await container
                .read(personnelRepositoryProvider)
                .currentCommanderTeam(session.username);
        if (team != teamId) return;
      }
      if (!context.mounted) return;
      final monthDate = analyticsDate(summary.start);
      final calendarData =
          await container.read(matrixRepositoryProvider).getTeamMonthlyCalendar(
                timId: teamId,
                timAdi: teamName,
                year: monthDate.year,
                month: monthDate.month,
              );
      if (!context.mounted) return;
      await TeamDutyCalendarModal.show(context, calendarData: calendarData);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.personnelXOpenTeamCalendarFailed(e.toString()),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final allPeople = summary.personnel;
    final maxScale = allPeople.fold<int>(
      summary.totalDays,
      (m, p) => math.max(m, p.xDays + p.leaveDays),
    );
    final legendDuties = summary.duties.map((d) => d.duty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showMatrixButton) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.personnelXTrackingTitle,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                key: const ValueKey('x-open-matrix'),
                onPressed: () => AppNavigator.toMonthlyMatrix(context),
                icon: const Icon(Icons.grid_on_rounded, size: 16),
                label: Text(l10n.personnelXMatrixButton),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (legendDuties.isNotEmpty) ...[
          PersonnelXDutyLegendBar(duties: legendDuties),
          const SizedBox(height: 12),
        ],
        if (allPeople.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.personnelXNoRecordsInPeriod),
          )
        else
          ..._buildGroupedTeams(
            context,
            allPeople,
            maxScale,
            countFmt,
            isDark,
          ),
      ],
    );
  }

  List<Widget> _buildGroupedTeams(
    BuildContext context,
    List<PersonnelXRow> people,
    int maxScale,
    NumberFormat countFmt,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final personnelById = {for (final p in personnel) p.id: p};
    final byTeam = <int?, List<PersonnelXRow>>{};
    for (final p in people) {
      byTeam.putIfAbsent(p.teamId, () => []).add(p);
    }

    final seenTeams = <int?>{};
    final orderedTeamIds = <int?>[
      for (final squad in orderDisplaySquads(squads))
        if (byTeam.containsKey(squad.id) && seenTeams.add(squad.id)) squad.id,
      for (final t in summary.teams)
        if (byTeam.containsKey(t.teamId) && seenTeams.add(t.teamId)) t.teamId,
      for (final key in byTeam.keys)
        if (key != null && seenTeams.add(key)) key,
      if (byTeam.containsKey(null) && seenTeams.add(null)) null,
    ];

    return [
      for (final tid in orderedTeamIds)
        Builder(builder: (context) {
          final members = List<PersonnelXRow>.from(byTeam[tid]!)
            ..sort((a, b) {
              final personA = personnelById[a.personnelId];
              final personB = personnelById[b.personnelId];
              if (personA != null && personB != null) {
                return comparePersonnelWithinTeam(personA, personB);
              }
              return compareAnalyticsPersonnelOrder(
                idA: a.personnelId,
                nameA: a.personnelName,
                rankA: a.rank,
                sortOrderA: a.sortOrder,
                idB: b.personnelId,
                nameB: b.personnelName,
                rankB: b.rank,
                sortOrderB: b.sortOrder,
              );
            });
          final teamInfo = tid == null ? null : summary.teamById(tid);
          final teamName = teamInfo?.teamName ?? members.first.teamName;

          return Card(
            key: ValueKey('x-group-${tid ?? 'none'}'),
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: ExpansionTile(
              initiallyExpanded: false,
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
              childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (tid != null)
                    IconButton(
                      key: ValueKey('x-team-cal-$tid'),
                      tooltip:
                          context.l10n.personnelXTeamMonthlyCalendarTooltip,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _openTeamCalendar(context, tid, teamName),
                      icon: Icon(
                        Icons.calendar_month_outlined,
                        size: 20,
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                context.l10n.analyticsPeopleFormattedCount('${members.length}'),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              children: [
                for (var i = 0; i < members.length; i++)
                  PersonnelXPersonCard(
                    rank: i + 1,
                    person: members[i],
                    maxScale: maxScale,
                    countFmt: countFmt,
                    isDark: isDark,
                    onTap: () => PersonnelCalendarSheet.show(
                      context,
                      personSummary: members[i],
                      initialMonth: analyticsDate(summary.start),
                    ),
                  ),
              ],
            ),
          );
        }),
    ];
  }
}
