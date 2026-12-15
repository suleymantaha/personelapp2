import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';

/// The detail route hosts the toolbar outside its scrolling content.
class TeamSelectionNotification extends Notification {
  TeamSelectionNotification(this.toolbar);
  final Widget? toolbar;
}

class TeamSelectionToolbar extends StatelessWidget {
  const TeamSelectionToolbar(
      {super.key,
      required this.teamCount,
      required this.personCount,
      required this.onCancel,
      required this.onSelectAll,
      this.onReassign,
      this.onExport,
      this.onDelete,
      this.onReport});
  final int teamCount;
  final int personCount;
  final VoidCallback onCancel;
  final VoidCallback onSelectAll;
  final VoidCallback? onReassign;
  final VoidCallback? onExport;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
        top: false,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    IconButton(
                        tooltip: l10n.teamSelectionCloseTooltip,
                        onPressed: onCancel,
                        icon: const Icon(Icons.close)),
                    Expanded(
                        child: Text(l10n.teamSelectionSelectedTeams(teamCount),
                            style: Theme.of(context).textTheme.titleSmall)),
                    TextButton(
                        key: const Key('team-selection-all'),
                        onPressed: onSelectAll,
                        child: Text(l10n.teamSelectionSelectAll)),
                  ]),
                  Text(l10n.teamSelectionPersonCount(personCount)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    if (onReassign != null)
                      Tooltip(
                          message: l10n.teamSelectionReassignDuty,
                          child: FilledButton.tonalIcon(
                              key: const Key('reassign-selected-teams'),
                              onPressed: teamCount == 0 ? null : onReassign,
                              icon: const Icon(Icons.edit_note, size: 18),
                              label: Text(l10n.teamSelectionReassignDuty))),
                    if (onExport != null)
                      FilledButton.tonalIcon(
                          key: const Key('export-selected-teams'),
                          onPressed: teamCount == 0 ? null : onExport,
                          icon: const Icon(Icons.ios_share, size: 18),
                          label: Text(l10n.archiveExportTakeOutputTitle)),
                    if (onDelete != null || onReport != null)
                      PopupMenuButton<String>(
                        key: const Key('selected-teams-more'),
                        tooltip: l10n.teamSelectionMoreActionsTooltip,
                        enabled: teamCount > 0,
                        onSelected: (value) => value == 'delete'
                            ? onDelete?.call()
                            : onReport?.call(),
                        itemBuilder: (_) => [
                          if (onReport != null)
                            PopupMenuItem(
                                value: 'report',
                                child: Text(
                                    l10n.activityDetailCreateTemgundrapDraft)),
                          if (onDelete != null)
                            PopupMenuItem(
                                value: 'delete',
                                key: const Key('delete-selected-teams'),
                                child: Text(
                                    l10n.teamSelectionRemoveFromActivity,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error))),
                        ],
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.more_horiz),
                              const SizedBox(width: 4),
                              Text(l10n.commonOther),
                            ])),
                      ),
                  ]),
                ],
              )),
        ));
  }
}
