import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';

class PersonnelXPersonCard extends StatelessWidget {
  const PersonnelXPersonCard({
    super.key,
    required this.rank,
    required this.person,
    required this.maxScale,
    required this.countFmt,
    required this.isDark,
    required this.onTap,
    this.showTeamSubtitle = false,
  });

  final int rank;
  final PersonnelXRow person;
  final int maxScale;
  final NumberFormat countFmt;
  final bool isDark;
  final VoidCallback onTap;
  final bool showTeamSubtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dutyEntries = person.dutyDays.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final breakdownText = dutyEntries
        .take(4)
        .map((e) => l10n.personnelXBreakdownDayItem(e.key, e.value))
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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 26,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$rank',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
                            if (person.rank.trim().isNotEmpty)
                              person.rank.trim(),
                            if (showTeamSubtitle && person.teamName.isNotEmpty)
                              person.teamName,
                            l10n.analyticsTasksFormattedCount(
                              countFmt.format(person.taskCount),
                            ),
                            if (person.maxConsecutiveXDays >= 2)
                              l10n.personnelXStreakShort(
                                person.maxConsecutiveXDays,
                              ),
                            if (person.leaveDays > 0)
                              l10n.personnelXLeaveShort(person.leaveDays),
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
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 54),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: person.xDays == 0
                            ? scheme.surfaceContainerHighest
                            : scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        l10n.analyticsXCountValue(
                          countFmt.format(person.xDays),
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: person.xDays == 0
                              ? scheme.onSurfaceVariant
                              : scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _dutyGroupedRibbon(context, dutyEntries),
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
    List<MapEntry<String, int>> dutyEntries,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final used =
        dutyEntries.fold<int>(0, (s, e) => s + e.value) + person.leaveDays;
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
                      context.l10n.personnelXRibbonLeaveBadge(person.leaveDays),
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
