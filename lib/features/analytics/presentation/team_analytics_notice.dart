import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/team_analytics.dart';
import 'team_report_details.dart';

class TeamAnalyticsNotice extends StatelessWidget {
  const TeamAnalyticsNotice({super.key, required this.data});
  final TeamAnalytics data;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(children: [
      if (data.duplicateAssignments > 0 || data.possibleDuplicateActivities > 0)
        Card(
            child: ExpansionTile(
          key: const ValueKey('analytics-record-checks'),
          title: Text(l10n.analyticsRecordChecksTitle),
          children: [
            ListTile(
              title: Text(
                l10n.analyticsRecordChecksDetail(
                  data.duplicateAssignments,
                  data.possibleDuplicateActivities,
                ),
              ),
            )
          ],
        )),
      if (data.unknownEntries.isNotEmpty)
        Card(
            child: ListTile(
          key: const ValueKey('analytics-unknown-teams'),
          leading: const Icon(Icons.info_outline_rounded),
          title: Text(
            l10n.analyticsUnknownTeamsCountTitle(data.unknownTeamAssignments),
          ),
          subtitle: Text(l10n.analyticsUnknownTeamsSubtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showTeamReportDetails(context,
              title: l10n.analyticsUnknownTeamsDetailTitle,
              explanation: l10n.analyticsUnknownTeamsDetailExplanation,
              data: TeamAnalytics(
                  filter: data.filter, entries: data.unknownEntries)),
        )),
    ]);
  }
}
