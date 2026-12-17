import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/team_analytics.dart';
import 'ledger_cell_detail_sheet.dart';

class TeamAnalyticsNotice extends StatelessWidget {
  const TeamAnalyticsNotice({super.key, required this.data});
  final TeamAnalytics data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (data.duplicateAssignments == 0 &&
        data.possibleDuplicateActivities == 0 &&
        data.unknownEntries.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        if (data.duplicateAssignments > 0 ||
            data.possibleDuplicateActivities > 0)
          Card(
            margin: const EdgeInsets.only(top: 8),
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
                ),
              ],
            ),
          ),
        if (data.unknownEntries.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              key: const ValueKey('analytics-unknown-teams'),
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(
                l10n.analyticsUnknownTeamsCountTitle(
                  data.unknownTeamAssignments,
                ),
              ),
              subtitle: Text(l10n.analyticsUnknownTeamsSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showUnknownEntriesSheet(context, data),
            ),
          ),
      ],
    );
  }
}
