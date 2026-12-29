import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import '../domain/team_analytics.dart';

class TeamAnalyticsFilters extends StatelessWidget {
  const TeamAnalyticsFilters(
      {super.key,
      required this.data,
      required this.onChanged,
      required this.expanded,
      required this.onToggle});
  final TeamAnalytics data;
  final ValueChanged<AnalyticsFilter> onChanged;
  final bool expanded;
  final VoidCallback onToggle;
  AnalyticsFilter get filter => data.filter;
  void _update(
          {int? team,
          String? duty,
          String? status,
          bool clearTeam = false,
          bool clearDuty = false}) =>
      onChanged(AnalyticsFilter(
          start: filter.start,
          end: filter.end,
          teamId: clearTeam ? null : team ?? filter.teamId,
          duty: clearDuty ? null : duty ?? filter.duty,
          status: status ?? filter.status));
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(children: [
      Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('analytics-filters-toggle'),
            onPressed: onToggle,
            icon: const Icon(Icons.tune_rounded),
            label: Text(
              expanded ? l10n.analyticsHideFilters : l10n.analyticsShowFilters,
            ),
          )),
      if (!expanded &&
          (filter.teamId != null ||
              filter.duty != null ||
              filter.status != AssignmentStatus.onaylandi))
        Text(
          l10n.analyticsActiveFilterSummary(
            filter.teamId == null
                ? l10n.analyticsAllTeamsLabel
                : data.teams[filter.teamId] ?? l10n.analyticsSelectedTeamFallback,
            filter.duty ?? l10n.analyticsAllDutiesLabel,
            _statusLabel(l10n, filter.status),
          ),
        ),
      if (expanded)
        LayoutBuilder(
            builder: (context, constraints) =>
                _buildDropdowns(context, data, constraints.maxWidth)),
    ]);
  }

  Widget _buildDropdowns(
      BuildContext context, TeamAnalytics data, double maxWidth) {
    final l10n = context.l10n;
    final isNarrow = maxWidth < 720;
    final fieldWidth = isNarrow ? maxWidth : (maxWidth - 24) / 3;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: fieldWidth,
          child: DropdownButtonFormField<int>(
            key: ValueKey('team-${filter.teamId}'),
            initialValue: filter.teamId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.monthlyReportColTeam,
              prefixIcon: const Icon(Icons.shield_outlined, size: 18),
              border: const OutlineInputBorder(),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              DropdownMenuItem<int>(
                child: Text(l10n.analyticsAllAuthorizedTeams),
              ),
              if (filter.teamId != null &&
                  !data.teams.containsKey(filter.teamId))
                DropdownMenuItem(
                  value: filter.teamId,
                  child: Text(l10n.analyticsSelectedTeamUnavailable),
                ),
              for (final teamId in data.orderedAvailableTeamIds)
                DropdownMenuItem(
                  value: teamId,
                  child: Text(
                    data.teams[teamId] ?? l10n.analyticsTeamFallbackName(teamId),
                  ),
                )
            ],
            onChanged: (id) => _update(team: id, clearTeam: id == null),
          ),
        ),
        SizedBox(
          width: fieldWidth,
          child: DropdownButtonFormField<String>(
            key: ValueKey('duty-${filter.duty}'),
            initialValue: filter.duty,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.analyticsDutyFieldLabel,
              prefixIcon: const Icon(Icons.military_tech_outlined, size: 18),
              border: const OutlineInputBorder(),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              DropdownMenuItem<String>(
                child: Text(l10n.analyticsAllDutiesLabel),
              ),
              for (final duty in {
                ...data.availableDuties,
                if (filter.duty != null) filter.duty!
              })
                DropdownMenuItem(value: duty, child: Text(duty))
            ],
            onChanged: (duty) => _update(duty: duty, clearDuty: duty == null),
          ),
        ),
        SizedBox(
          width: fieldWidth,
          child: DropdownButtonFormField<String>(
            key: const ValueKey('analytics-status'),
            initialValue: filter.status,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.analyticsApprovalStatusFieldLabel,
              prefixIcon: const Icon(Icons.verified_outlined, size: 18),
              border: const OutlineInputBorder(),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              for (final status in const [
                AssignmentStatus.onaylandi,
                AssignmentStatus.beklemede,
                AssignmentStatus.reddedildi,
              ])
                DropdownMenuItem(
                  value: status,
                  child: Text(_statusLabel(l10n, status)),
                )
            ],
            onChanged: (status) => _update(status: status),
          ),
        ),
      ],
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
        AssignmentStatus.beklemede => l10n.analyticsStatusPending,
        AssignmentStatus.reddedildi => l10n.analyticsStatusRejected,
        _ => l10n.analyticsStatusApprovedShort,
      };
}
