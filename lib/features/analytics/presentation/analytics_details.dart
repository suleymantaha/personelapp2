import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../domain/team_analytics.dart';
import 'analytics_colors.dart';

class AnalyticsDetails extends StatelessWidget {
  const AnalyticsDetails({super.key, required this.data});
  final TeamAnalytics data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final ids = data.orderedTeamIds;

    if (ids.isEmpty && data.unknownEntries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.folder_off_outlined,
                  size: 48, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                l10n.analyticsNoDutyDetailsFound,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(Icons.account_tree_outlined,
                  size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.analyticsDutyDetailBreakdownTitle,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final id in ids) _teamCard(context, id, isDark),
        if (data.unknownEntries.isNotEmpty)
          _unknownEntriesCard(context, isDark),
      ],
    );
  }

  Widget _teamCard(BuildContext context, int id, bool isDark) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final teamSlice = data.forTeam(id);
    final teamName = data.teams[id] ?? l10n.analyticsTeamFallbackName(id);
    final m = teamSlice.metrics;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(dividerColor: VisualPalette.transparent),
          child: ExpansionTile(
            key: ValueKey('analytics-team-$id'),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.shield_rounded,
                  color: theme.colorScheme.primary, size: 22),
            ),
            title: Text(
              teamName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text(
              l10n.analyticsTeamCardSubtitle(
                m.participations,
                m.dutyDays,
                m.uniquePersonnel,
                m.personnelTasks,
              ),
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            childrenPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            children: [
              for (final duty in teamSlice.duties)
                _duty(context, id, duty, isDark),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _duty(BuildContext context, int team, String duty, bool isDark) {
    final theme = Theme.of(context);
    final slice = data.forTeam(team).forDuty(duty);
    final m = slice.metrics;
    final dates = slice.entries.expand((e) => e.coveredDates).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(dividerColor: VisualPalette.transparent),
          child: ExpansionTile(
            key: ValueKey('analytics-duty-$team-$duty'),
            leading: Icon(Icons.military_tech_outlined,
                color: context.pendingColor, size: 20),
            title: Text(
              duty,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              context.l10n.analyticsDutyTileSubtitle(
                m.participations,
                m.dutyDays,
                m.uniquePersonnel,
              ),
              style: TextStyle(
                  fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant),
            ),
            childrenPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            children: [
              for (final date in dates)
                _date(context, team, duty, date, slice.entries, isDark),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _date(
    BuildContext context,
    int team,
    String duty,
    String date,
    List<AnalyticsEntry> entries,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final day = entries.where((e) => e.coveredDates.contains(date)).toList();
    final activities = day.map((e) => e.activityId).toSet();

    String formattedDate;
    try {
      final parsed = DateTime.parse(date);
      formattedDate = DateFormat('dd MMMM yyyy, EEEE', 'tr_TR').format(parsed);
    } catch (_) {
      formattedDate = date;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(dividerColor: VisualPalette.transparent),
          child: ExpansionTile(
            key: ValueKey('analytics-date-$team-$duty-$date'),
            dense: true,
            leading: Icon(Icons.event_outlined,
                size: 18, color: AnalyticsColors.days(context)),
            title: Text(
              formattedDate,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Text(
              context.l10n.analyticsActivitiesCountLabel(activities.length),
              style: TextStyle(
                  fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
            ),
            childrenPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            children: [
              for (final id in activities)
                _activity(context, team, duty, date, id, day, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activity(
    BuildContext context,
    int team,
    String duty,
    String date,
    int id,
    List<AnalyticsEntry> day,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final entries = day.where((e) => e.activityId == id).toList();
    final source = entries.first;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(dividerColor: VisualPalette.transparent),
          child: ExpansionTile(
            key: ValueKey('analytics-activity-$team-$duty-$date-$id'),
            dense: true,
            leading: const Icon(Icons.assignment_outlined, size: 18),
            title: Text(
              source.activityName,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
            subtitle: Text(
              source.sourceDate == date
                  ? context.l10n.analyticsActivitySubtitleSameDay(
                      entries.length,
                      source.status,
                    )
                  : context.l10n.analyticsActivitySubtitleWithSourceDate(
                      entries.length,
                      source.status,
                      source.sourceDate,
                    ),
              style: TextStyle(
                  fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
            ),
            children: [
              for (final entry in entries)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 12,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.15),
                    child: Text(
                      entry.personnelName.isNotEmpty
                          ? entry.personnelName[0].toUpperCase()
                          : 'P',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    entry.personnelName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                  subtitle: Text(
                    entry.duty,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AnalyticsColors.teamParticipation(context)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      entry.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AnalyticsColors.teamParticipation(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unknownEntriesCard(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        color: context.customColors.statusPendingBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.pendingColor),
        ),
        child: ExpansionTile(
          leading:
              Icon(Icons.help_outline_rounded, color: context.pendingColor),
          title: Text(
            context.l10n.analyticsUnknownHistoricalAssignmentsTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
          ),
          subtitle: Text(
            context.l10n.analyticsUnknownHistoricalAssignmentsSubtitle,
            style: const TextStyle(fontSize: 11.5),
          ),
          children: [
            for (final entry in data.unknownEntries)
              ListTile(
                dense: true,
                title: Text('${entry.sourceDate} · ${entry.duty}'),
                subtitle: Text(
                  '${entry.activityName} · ${entry.personnelName}\n${entry.teamName}',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
