import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/team_duty_analytics_dto.dart';

class TeamDutyDayGroupCard extends StatelessWidget {
  const TeamDutyDayGroupCard({
    super.key,
    required this.group,
    required this.groupIndex,
  });

  final TeamDutyGroupDto group;
  final int groupIndex;

  String _statusLabel(BuildContext context, String status) => switch (status) {
        AssignmentStatus.onaylandi => context.l10n.statusApproved,
        AssignmentStatus.beklemede => context.l10n.statusPending,
        AssignmentStatus.reddedildi => context.l10n.statusRejected,
        _ => status,
      };

  Color _statusColor(BuildContext context, String status) => switch (status) {
        AssignmentStatus.onaylandi => context.approvedColor,
        AssignmentStatus.beklemede => context.warningColor,
        AssignmentStatus.reddedildi => context.rejectedColor,
        _ => context.textSecondary,
      };

  Widget _personChip(
    BuildContext context,
    int index, {
    required double width,
  }) {
    final name = group.personelAdlari[index];
    final isDuplicate =
        group.personelAdlari.where((value) => value == name).length > 1;
    final id =
        group.personelIds.length > index ? group.personelIds[index] : null;
    final label = isDuplicate && id != null ? '$name (#$id)' : name;

    return SizedBox(
      key: ValueKey('team-day-person-chip-$groupIndex-$index'),
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: context.textSecondary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(context, group.durum);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: ExpansionTile(
        key: ValueKey('team-day-group-$groupIndex'),
        initiallyExpanded: groupIndex == 0,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        title: Text(
          group.gorev,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Row(
          children: [
            Text(
              context.l10n
                  .bulkImportBlockPersonnelCount(group.personelAdlari.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                _statusLabel(context, group.durum),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        children: [
          if (group.devamEdenPersonelIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.matrixContinuingFromPreviousDay(
                    group.devamEdenPersonelIds.length,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.textSecondary,
                  ),
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
              final cols = largeText || constraints.maxWidth < 260
                  ? 1
                  : constraints.maxWidth >= 520
                      ? 3
                      : 2;
              const gap = 8.0;
              final tileWidth = (constraints.maxWidth - (cols - 1) * gap) / cols;
              return Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < group.personelAdlari.length; i++)
                      _personChip(context, i, width: tileWidth),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
