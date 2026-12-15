import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/services/task_team_repair_service.dart';

class TaskTeamRepairPreviewContent extends StatelessWidget {
  const TaskTeamRepairPreviewContent({required this.preview, super.key});
  final TaskTeamRepairPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.taskTeamRepairPreviewDescription),
        const SizedBox(height: 12),
        Text(
          l10n.taskTeamRepairPreviewCounts(
            preview.unknownCount,
            preview.outsideCount,
          ),
        ),
        const SizedBox(height: 12),
        if (preview.candidates.isEmpty)
          Text(l10n.taskTeamRepairNoCandidates)
        else ...[
          Text(l10n.taskTeamRepairSuggestedHeader(preview.candidates.length)),
          const SizedBox(height: 8),
          SizedBox(
            height: 220,
            child: ListView.builder(
              itemCount: preview.candidates.length,
              itemBuilder: (context, index) {
                final row = preview.candidates[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.taskTeamRepairCandidateTitle(
                      row.assignmentId,
                      row.activityId,
                      row.personnelId,
                    ),
                  ),
                  subtitle: Text(
                    l10n.taskTeamRepairCandidateSubtitle(
                      row.date,
                      row.teamName,
                      '${row.teamId ?? l10n.taskTeamRepairNoneId}',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.taskTeamRepairSecurityNotice),
        ],
      ],
    );
  }
}
