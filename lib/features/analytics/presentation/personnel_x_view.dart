import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import '../domain/x_day_summary.dart';

enum _PersonnelSort { mostX, effectiveRate, leastX, name }

class PersonnelXView extends StatefulWidget {
  const PersonnelXView({super.key, required this.summary});

  final AnalyticsExecutiveSummary summary;

  @override
  State<PersonnelXView> createState() => _PersonnelXViewState();
}

class _PersonnelXViewState extends State<PersonnelXView> {
  _PersonnelSort _sort = _PersonnelSort.mostX;
  bool _groupByTeam = true;
  int? _teamFilter;
  final Set<int?> _expandedTeams = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final allPeople = widget.summary.personnel;
    final teamIds = widget.summary.teams.map((t) => t.teamId).toSet();
    final activeTeamFilter =
        _teamFilter != null && teamIds.contains(_teamFilter)
            ? _teamFilter
            : null;

    final people = allPeople
        .where((p) => activeTeamFilter == null || p.teamId == activeTeamFilter)
        .toList();
    people.sort(_comparator);

    final maxScale = allPeople.fold<int>(
      widget.summary.totalDays,
      (m, p) => math.max(m, p.xDays + p.leaveDays),
    );
    final legendDuties =
        widget.summary.duties.take(5).map((d) => d.duty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _chip(
              context,
              key: const ValueKey('x-mode-grouped'),
              label: 'Timlere göre',
              selected: _groupByTeam,
              onSelected: () => setState(() => _groupByTeam = true),
            ),
            _chip(
              context,
              key: const ValueKey('x-mode-flat'),
              label: 'Tüm liste',
              selected: !_groupByTeam,
              onSelected: () => setState(() => _groupByTeam = false),
            ),
            _chip(
              context,
              key: const ValueKey('x-sort-desc'),
              label: 'En çok X',
              selected: _sort == _PersonnelSort.mostX,
              onSelected: () => setState(() => _sort = _PersonnelSort.mostX),
            ),
            _chip(
              context,
              key: const ValueKey('x-sort-effective'),
              label: 'Fiili %',
              selected: _sort == _PersonnelSort.effectiveRate,
              onSelected: () =>
                  setState(() => _sort = _PersonnelSort.effectiveRate),
            ),
            _chip(
              context,
              key: const ValueKey('x-sort-asc'),
              label: 'En az X',
              selected: _sort == _PersonnelSort.leastX,
              onSelected: () => setState(() => _sort = _PersonnelSort.leastX),
            ),
            _chip(
              context,
              key: const ValueKey('x-sort-name'),
              label: 'İsim (A-Z)',
              selected: _sort == _PersonnelSort.name,
              onSelected: () => setState(() => _sort = _PersonnelSort.name),
            ),
          ],
        ),
        if (!_groupByTeam && widget.summary.teams.length > 1) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _chip(
                    context,
                    key: const ValueKey('x-team-all'),
                    label: 'Tüm timler',
                    selected: activeTeamFilter == null,
                    onSelected: () => setState(() => _teamFilter = null),
                  ),
                ),
                for (final team in widget.summary.teams)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _chip(
                      context,
                      key: ValueKey('x-team-filter-${team.teamId}'),
                      label: '${team.teamName} (${team.totalXDays} X)',
                      selected: activeTeamFilter == team.teamId,
                      onSelected: () => setState(() => _teamFilter =
                          activeTeamFilter == team.teamId
                              ? null
                              : team.teamId),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (legendDuties.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final duty in legendDuties)
                _legendDot(context, duty, _dutyColor(context, duty, isDark)),
              _legendDot(
                context,
                'İZ/RAP',
                theme.colorScheme.outline.withValues(alpha: 0.7),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        if (people.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Seçilen dönemde çarpı (X) kaydı bulunamadı.'),
          )
        else if (_groupByTeam)
          ..._buildGroupedTeams(context, people, maxScale, countFmt, avgFmt, isDark)
        else
          for (var i = 0; i < people.length; i++)
            _personTile(context, i + 1, people[i], maxScale, countFmt, isDark),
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
    final byTeam = <int?, List<PersonnelXRow>>{};
    for (final p in people) {
      byTeam.putIfAbsent(p.teamId, () => []).add(p);
    }
    final orderedTeamIds = <int?>[
      for (final t in widget.summary.teams)
        if (byTeam.containsKey(t.teamId)) t.teamId,
      if (byTeam.containsKey(null)) null,
    ];

    return [
      for (final tid in orderedTeamIds)
        Builder(builder: (context) {
          final members = byTeam[tid]!;
          final teamInfo = tid == null ? null : widget.summary.teamById(tid);
          final title = teamInfo?.teamName ?? members.first.teamName;
          final totalX = teamInfo?.totalXDays ??
              members.fold<int>(0, (s, p) => s + p.xDays);
          final avgX = members.isEmpty ? 0.0 : totalX / members.length;
          return Card(
            key: ValueKey('x-group-${tid ?? 'none'}'),
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: ExpansionTile(
              initiallyExpanded: _expandedTeams.contains(tid),
              onExpansionChanged: (open) => setState(() {
                if (open) {
                  _expandedTeams.add(tid);
                } else {
                  _expandedTeams.remove(tid);
                }
              }),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${countFmt.format(totalX)} X',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                '${members.length} kişi · Ort. ${avgFmt.format(avgX)} X',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              children: [
                for (var i = 0; i < members.length; i++)
                  _personTile(
                      context, i + 1, members[i], maxScale, countFmt, isDark),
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
    NumberFormat fmt,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final effPct = (person.effectiveRate * 100).round();
    final dutyEntries = person.dutyDays.entries.toList();
    final dutySum = dutyEntries.fold<int>(0, (s, e) => s + e.value);
    final remaining = math.max(0, maxScale - (dutySum + person.leaveDays));

    return Card(
      key: ValueKey('x-person-${person.personnelId}'),
      margin: const EdgeInsets.only(top: 6),
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: InkWell(
        onTap: () => AppNavigator.toMonthlyMatrix(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      '$rank.',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      person.personnelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${fmt.format(person.xDays)} X',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    person.leaveDays > 0
                        ? '%$effPct · ${person.leaveDays} İZ'
                        : '%$effPct',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: theme.colorScheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                key: ValueKey('x-ribbon-${person.personnelId}'),
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  height: 18,
                  child: Row(
                    children: [
                      for (final item in dutyEntries)
                        Expanded(
                          flex: item.value,
                          child: Container(
                            margin: const EdgeInsets.only(right: 1.5),
                            color: _dutyColor(context, item.key, isDark),
                            alignment: Alignment.center,
                            child: Text(
                              item.value >= 3
                                  ? '${DutyAbbreviationMapper.getAbbreviation(item.key)} ${item.value}'
                                  : '${item.value}',
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      if (person.leaveDays > 0)
                        Expanded(
                          flex: person.leaveDays,
                          child: Container(
                            margin: const EdgeInsets.only(right: 1.5),
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.55),
                            alignment: Alignment.center,
                            child: Text(
                              person.leaveDays >= 3
                                  ? 'İZ ${person.leaveDays}'
                                  : '${person.leaveDays}',
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      if (remaining > 0)
                        Expanded(
                          flex: remaining,
                          child: Container(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.65),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    final theme = Theme.of(context);
    return ChoiceChip(
      key: key,
      label: Text(
        label,
        style: TextStyle(
          color: selected
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedColor: theme.colorScheme.primaryContainer,
      checkmarkColor: theme.colorScheme.onPrimaryContainer,
      onSelected: (_) => onSelected(),
    );
  }

  Widget _legendDot(BuildContext context, String label, Color color) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      );

  Color _dutyColor(BuildContext context, String duty, bool isDark) {
    final upper = duty.toUpperCase();
    if (upper.contains('METİ') || upper.contains('METI')) {
      return isDark ? const Color(0xFF6B9E28) : const Color(0xFF4D771A);
    }
    if (upper.contains('HEYBET')) {
      return isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    }
    if (upper.contains('HAZIR KITA')) {
      return isDark ? const Color(0xFFD98B0A) : const Color(0xFFB4690E);
    }
    if (upper.contains('GÜLÜŞKÜR') || upper.contains('GULUSKUR')) {
      return isDark ? const Color(0xFF0EA5E9) : const Color(0xFF0284C7);
    }
    if (upper.contains('NÖB') || upper.contains('NOB')) {
      return isDark ? const Color(0xFFDC2626) : const Color(0xFFB91C1C);
    }
    return Theme.of(context).colorScheme.secondary;
  }

  int _comparator(PersonnelXRow a, PersonnelXRow b) => switch (_sort) {
        _PersonnelSort.mostX => _compareDesc(a, b),
        _PersonnelSort.effectiveRate => _compareEffective(a, b),
        _PersonnelSort.leastX => _compareAsc(a, b),
        _PersonnelSort.name => a.personnelName.compareTo(b.personnelName),
      };

  int _compareDesc(PersonnelXRow a, PersonnelXRow b) {
    final byX = b.xDays.compareTo(a.xDays);
    return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
  }

  int _compareEffective(PersonnelXRow a, PersonnelXRow b) {
    final byEff = b.effectiveRate.compareTo(a.effectiveRate);
    return byEff != 0 ? byEff : _compareDesc(a, b);
  }

  int _compareAsc(PersonnelXRow a, PersonnelXRow b) {
    final byX = a.xDays.compareTo(b.xDays);
    return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
  }
}
