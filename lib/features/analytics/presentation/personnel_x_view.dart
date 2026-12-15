import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/x_day_summary.dart';

enum _PersonnelSort { mostX, leastX, name }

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
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final allPeople = widget.summary.personnel;
    final teamIds = widget.summary.teams.map((t) => t.teamId).toSet();
    final activeTeamFilter =
        _teamFilter != null && teamIds.contains(_teamFilter)
            ? _teamFilter
            : null;

    final people = allPeople
        .where(
            (p) => activeTeamFilter == null || p.teamId == activeTeamFilter)
        .toList();
    people.sort((a, b) => switch (_sort) {
          _PersonnelSort.mostX => _compareDesc(a, b),
          _PersonnelSort.leastX => _compareAsc(a, b),
          _PersonnelSort.name => a.personnelName.compareTo(b.personnelName),
        });

    final maxX =
        allPeople.fold<int>(1, (m, p) => p.xDays > m ? p.xDays : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Personel Çarpı (X) Takibi',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Her personelin seçili dönemdeki net çarpı (X) gün sayısı ve görev kırılımı.',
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
        const SizedBox(height: 12),
        if (people.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Seçilen dönemde çarpı (X) kaydı bulunamadı.'),
          )
        else
          for (var i = 0; i < people.length; i++)
            _personCard(context, i + 1, people[i], maxX, countFmt),
        if (widget.summary.duties.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Görev Türü Özeti',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final duty in widget.summary.duties)
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                title: Text(duty.duty,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  '${countFmt.format(duty.taskCount)} görev · '
                  '${countFmt.format(duty.uniquePersonnel)} kişi · '
                  '${countFmt.format(duty.teamCount)} tim',
                ),
                trailing: Text(
                  '${countFmt.format(duty.totalXDays)} X',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _personCard(
    BuildContext context,
    int rank,
    PersonnelXRow person,
    int maxX,
    NumberFormat fmt,
  ) {
    final theme = Theme.of(context);
    final ratio = maxX == 0 ? 0.0 : person.xDays / maxX;
    final topDuties = person.dutyDays.entries.take(4).toList();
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
                  radius: 14,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.12),
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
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
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${person.teamName} · ${fmt.format(person.taskCount)} görev',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            if (topDuties.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final entry in topDuties)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${entry.key}: ${entry.value} X',
                        style: theme.textTheme.labelSmall,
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

  int _compareDesc(PersonnelXRow a, PersonnelXRow b) {
    final byX = b.xDays.compareTo(a.xDays);
    return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
  }

  int _compareAsc(PersonnelXRow a, PersonnelXRow b) {
    final byX = a.xDays.compareTo(b.xDays);
    return byX != 0 ? byX : a.personnelName.compareTo(b.personnelName);
  }
}
