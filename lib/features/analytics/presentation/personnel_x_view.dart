import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import 'personnel_calendar_sheet.dart';

class PersonnelXView extends StatelessWidget {
  const PersonnelXView({
    super.key,
    required this.summary,
    this.showMatrixButton = true,
  });

  final AnalyticsExecutiveSummary summary;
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
          SnackBar(content: Text('Tim takvimi açılamadı: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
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
                  'Personel Çarpı (X) Takibi',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                key: const ValueKey('x-open-matrix'),
                onPressed: () => AppNavigator.toMonthlyMatrix(context),
                icon: const Icon(Icons.grid_on_rounded, size: 16),
                label: const Text('Matris'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (legendDuties.isNotEmpty) ...[
          _DutyColorLegendBar(duties: legendDuties),
          const SizedBox(height: 12),
        ],
        if (allPeople.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Seçilen dönemde çarpı (X) kaydı bulunamadı.'),
          )
        else
          ..._buildGroupedTeams(
            context,
            allPeople,
            maxScale,
            countFmt,
            avgFmt,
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
    NumberFormat avgFmt,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final byTeam = <int?, List<PersonnelXRow>>{};
    for (final p in people) {
      byTeam.putIfAbsent(p.teamId, () => []).add(p);
    }

    final orderedTeamIds = <int?>[
      for (final t in summary.teams)
        if (byTeam.containsKey(t.teamId)) t.teamId,
      for (final key in byTeam.keys)
        if (!summary.teams.any((t) => t.teamId == key)) key,
    ];

    return [
      for (final tid in orderedTeamIds)
        Builder(builder: (context) {
          final members = List<PersonnelXRow>.from(byTeam[tid]!)
            ..sort((a, b) {
              final c = b.xDays.compareTo(a.xDays);
              return c != 0 ? c : a.personnelName.compareTo(b.personnelName);
            });
          final teamInfo = tid == null ? null : summary.teamById(tid);
          final teamName = teamInfo?.teamName ?? members.first.teamName;
          final totalX = members.fold<int>(0, (s, p) => s + p.xDays);
          final avgX = members.isEmpty ? 0.0 : totalX / members.length;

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
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${countFmt.format(totalX)} X',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (tid != null)
                    IconButton(
                      key: ValueKey('x-team-cal-$tid'),
                      tooltip: 'Tim aylık takvimi',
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
                '${members.length} kişi · Ort. ${avgFmt.format(avgX)} X',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              children: [
                for (var i = 0; i < members.length; i++)
                  _personTile(
                    context,
                    i + 1,
                    members[i],
                    maxScale,
                    countFmt,
                    isDark,
                  ),
              ],
            ),
          );
        }),
    ];
  }

  Widget _personTile(
    BuildContext context,
    int rank,
    PersonnelXRow person,
    int maxScale,
    NumberFormat countFmt,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pct = (person.effectiveRate * 100).round();
    final dutyEntries = person.dutyDays.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final breakdownText = dutyEntries
        .take(4)
        .map((e) => '${e.key}: ${e.value}g')
        .join(' · ');

    return Card(
      key: ValueKey('x-person-${person.personnelId}'),
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: () => PersonnelCalendarSheet.show(
          context,
          personSummary: person,
          initialMonth: analyticsDate(summary.start),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: scheme.surfaceContainerHighest,
                    child: Text(
                      '$rank',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          person.personnelName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          [
                            '${countFmt.format(person.taskCount)} görev',
                            if (person.maxConsecutiveXDays >= 2)
                              '${person.maxConsecutiveXDays}g seri',
                            if (person.leaveDays > 0) '${person.leaveDays}g iz/rap',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          '${countFmt.format(person.xDays)} X',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '%$pct Fiili',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _dutyGroupedRibbon(
                context,
                person,
                dutyEntries,
                maxScale,
                isDark,
              ),
              if (breakdownText.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  breakdownText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _dutyGroupedRibbon(
    BuildContext context,
    PersonnelXRow person,
    List<MapEntry<String, int>> dutyEntries,
    int maxScale,
    bool isDark,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final used = dutyEntries.fold<int>(0, (s, e) => s + e.value) + person.leaveDays;
    final scale = math.max(maxScale, math.max(used, 1));
    final empty = math.max(0, scale - used);

    return ClipRRect(
      key: ValueKey('x-ribbon-${person.personnelId}'),
      borderRadius: BorderRadius.circular(7),
      child: Container(
        height: 22,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        child: Row(
          children: [
            for (final entry in dutyEntries)
              if (entry.value > 0)
                Expanded(
                  flex: entry.value,
                  child: Container(
                    margin: const EdgeInsets.only(right: 1),
                    color: DutyColorPalette.colorFor(entry.key, isDark: isDark),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${_shortDuty(entry.key)} ${entry.value}',
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            if (person.leaveDays > 0)
              Expanded(
                flex: person.leaveDays,
                child: Container(
                  margin: const EdgeInsets.only(right: 1),
                  color: scheme.outline.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'İZ ${person.leaveDays}',
                      maxLines: 1,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            if (empty > 0) Spacer(flex: empty),
          ],
        ),
      ),
    );
  }

  String _shortDuty(String duty) {
    final abbr = DutyAbbreviationMapper.getAbbreviation(duty).trim();
    if (abbr.isNotEmpty && abbr.length <= 5) return abbr;
    final clean = duty.trim();
    return clean.length <= 4 ? clean : clean.substring(0, 4);
  }
}

class _DutyColorLegendBar extends StatefulWidget {
  const _DutyColorLegendBar({required this.duties});

  final List<String> duties;

  @override
  State<_DutyColorLegendBar> createState() => _DutyColorLegendBarState();
}

class _DutyColorLegendBarState extends State<_DutyColorLegendBar> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final items = <(String, Color)>[
      for (final d in widget.duties)
        (d, DutyColorPalette.colorFor(d, isDark: isDark)),
      ('İZ/RAP', scheme.outline),
    ];

    return Container(
      key: const ValueKey('x-duty-legend'),
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, size: 15, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Görev Renkleri (${items.length})',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (items.length > 4)
                InkWell(
                  key: const ValueKey('x-legend-toggle'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _expanded ? 'Daralt' : 'Tümü',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          _expanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: 16,
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (!_expanded)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        right: i == items.length - 1 ? 0 : 6,
                      ),
                      child: _pill(context, items[i].$1, items[i].$2, isDark),
                    ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 520 ? 3 : 2;
                final cellWidth =
                    (constraints.maxWidth - (cols - 1) * 6) / cols;
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final item in items)
                      SizedBox(
                        width: cellWidth,
                        child: _pill(
                          context,
                          item.$1,
                          item.$2,
                          isDark,
                          expand: true,
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _pill(
    BuildContext context,
    String label,
    Color color,
    bool isDark, {
    bool expand = false,
  }) {
    final theme = Theme.of(context);
    final textColor = isDark
        ? Color.lerp(color, Colors.white, 0.45)!
        : Color.lerp(color, Colors.black, 0.30)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.50 : 0.40),
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          if (expand)
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}
