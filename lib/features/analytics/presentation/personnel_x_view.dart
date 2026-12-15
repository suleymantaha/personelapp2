import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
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
  int? _teamFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final allPeople = widget.summary.personnel;
    final teamIds = widget.summary.teams.map((t) => t.teamId).toSet();
    final activeTeamFilter =
        _teamFilter != null && teamIds.contains(_teamFilter)
            ? _teamFilter
            : null;

    final people = allPeople
        .where((p) => activeTeamFilter == null || p.teamId == activeTeamFilter)
        .toList();
    people.sort((a, b) => switch (_sort) {
          _PersonnelSort.mostX => _compareDesc(a, b),
          _PersonnelSort.effectiveRate => _compareEffective(a, b),
          _PersonnelSort.leastX => _compareAsc(a, b),
          _PersonnelSort.name => a.personnelName.compareTo(b.personnelName),
        });

    final maxScale = allPeople.fold<int>(
      widget.summary.totalDays,
      (m, p) => math.max(m, p.xDays + p.leaveDays),
    );
    final legendDuties =
        widget.summary.duties.take(5).map((d) => d.duty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Personel Görev & Çarpı (X) Şeridi',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Şeritler görev türüne göre gruplanır; her renkli blok o görevde geçen net gün sayısını gösterir.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              key: const ValueKey('x-sort-desc'),
              label: const Text('En çok X'),
              selected: _sort == _PersonnelSort.mostX,
              onSelected: (_) => setState(() => _sort = _PersonnelSort.mostX),
            ),
            ChoiceChip(
              key: const ValueKey('x-sort-effective'),
              label: const Text('Fiili %'),
              selected: _sort == _PersonnelSort.effectiveRate,
              onSelected: (_) =>
                  setState(() => _sort = _PersonnelSort.effectiveRate),
            ),
            ChoiceChip(
              key: const ValueKey('x-sort-asc'),
              label: const Text('En az X'),
              selected: _sort == _PersonnelSort.leastX,
              onSelected: (_) => setState(() => _sort = _PersonnelSort.leastX),
            ),
            ChoiceChip(
              key: const ValueKey('x-sort-name'),
              label: const Text('İsim (A-Z)'),
              selected: _sort == _PersonnelSort.name,
              onSelected: (_) => setState(() => _sort = _PersonnelSort.name),
            ),
          ],
        ),
        if (widget.summary.teams.length > 1) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: const Text('Tüm timler'),
                    selected: activeTeamFilter == null,
                    onSelected: (_) => setState(() => _teamFilter = null),
                  ),
                ),
                for (final team in widget.summary.teams)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text('${team.teamName} (${team.totalXDays} X)'),
                      selected: activeTeamFilter == team.teamId,
                      onSelected: (_) => setState(() => _teamFilter =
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
        else
          for (var i = 0; i < people.length; i++)
            _personCard(context, i + 1, people[i], maxScale, countFmt, isDark),
      ],
    );
  }

  Widget _personCard(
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
    final totalUsed = dutySum + person.leaveDays;
    final remaining = math.max(0, maxScale - totalUsed);

    return Card(
      key: ValueKey('x-person-${person.personnelId}'),
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.14),
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.personnelName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${person.teamName} · ${fmt.format(person.taskCount)} görev'
                        '${person.maxConsecutiveXDays >= 4 ? ' · ${person.maxConsecutiveXDays}g seri' : ''}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${fmt.format(person.xDays)} X',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      person.leaveDays > 0
                          ? '%$effPct · ${person.leaveDays} İZ'
                          : '%$effPct Fiili',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Duty-grouped proportional stacked ribbon
            ClipRRect(
              key: ValueKey('x-ribbon-${person.personnelId}'),
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 22,
                child: Row(
                  children: [
                    for (final item in dutyEntries)
                      Expanded(
                        flex: item.value,
                        child: Tooltip(
                          message: '${item.key}: ${item.value} gün',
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
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (person.leaveDays > 0)
                      Expanded(
                        flex: person.leaveDays,
                        child: Tooltip(
                          message: 'İzin/Rapor: ${person.leaveDays} gün',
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
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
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
            if (dutyEntries.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final entry in dutyEntries.take(5))
                    Text(
                      '${entry.key}: ${entry.value}g',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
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
