import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/matrix/domain/team_duty_analytics_dto.dart';

class TeamDutyCalendarDayTile extends StatelessWidget {
  const TeamDutyCalendarDayTile({
    super.key,
    required this.dayNumber,
    required this.monthName,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int dayNumber;
  final String monthName;
  final TeamDayDutyDto? day;
  final bool selected;
  final VoidCallback? onTap;

  String _dutyLabel(BuildContext context, TeamDayDutyDto d) {
    if (d.gorevGruplari.isEmpty) return d.gorevKodu;
    if (d.gorevGruplari.length > 1) {
      return context.l10n.matrixGroupCountLabel(d.gorevGruplari.length);
    }
    return DutyAbbreviationMapper.getAbbreviation(d.gorevGruplari.first.gorev);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasDuty = day != null && day!.gorevKodu.isNotEmpty;
    final color = hasDuty
        ? DutyAbbreviationMapper.getTextColor(day!.gorevTamAdi, isDark: isDark)
        : context.textSecondary;
    final background = hasDuty
        ? day!.gorevGruplari.length > 1
            ? context.colorScheme.surfaceContainerHigh
            : DutyAbbreviationMapper.getBadgeBgColor(
                day!.gorevTamAdi,
                isDark: isDark,
              )
        : context.colorScheme.surfaceContainer;

    return Semantics(
      button: day != null,
      label: '$dayNumber $monthName${hasDuty ? ', ${day!.gorevTamAdi}' : ''}',
      child: Material(
        key: ValueKey('team-calendar-tile-$dayNumber'),
        color: selected
            ? context.accentOrOlive.withValues(alpha: 0.24)
            : background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected
                ? context.accentOrOlive
                : (hasDuty
                    ? color.withValues(alpha: 0.4)
                    : context.cardBorderColor),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('team-calendar-day-$dayNumber'),
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNumber',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: context.textPrimary,
                    ),
                  ),
                  if (hasDuty) ...[
                    const SizedBox(height: 2),
                    Text(
                      _dutyLabel(context, day!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      '${day!.gorevliPersonelAdlari.length}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                      ),
                    ),
                  ] else
                    Text(
                      '–',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
