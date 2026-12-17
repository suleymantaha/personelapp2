import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';

Future<void> showDashboardUnassignedSheet(
  BuildContext context, {
  required DashboardDayPlan plan,
  required Map<int, String> squadNames,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _DashboardUnassignedSheet(
      plan: plan,
      squadNames: squadNames,
    ),
  );
}

class _DashboardUnassignedSheet extends StatelessWidget {
  const _DashboardUnassignedSheet({
    required this.plan,
    required this.squadNames,
  });

  final DashboardDayPlan plan;
  final Map<int, String> squadNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateLabel = DateFormat('d MMMM yyyy', 'tr_TR').format(plan.date);
    final people = plan.unassignedPersonnel;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.dashboardUnassignedSheetTitle(people.length),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.dashboardUnassignedSheetSubtitle(dateLabel),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.textSecondary,
                  ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: people.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final person = people[index];
                  final squad = person.timId != null
                      ? (squadNames[person.timId!] ??
                          l10n.dashboardUnassignedTeamFallback)
                      : l10n.dashboardUnassignedTeamFallback;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.cardBorderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person.adSoyad,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                person.rutbe,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.accentSubtleBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            squad,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: context.accentOrOlive,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('unassigned-sheet-assign-button'),
              onPressed: () {
                Navigator.of(context).pop();
                AppNavigator.toActivityForm(
                  context,
                  initialDate: plan.date,
                );
              },
              icon: const Icon(Icons.edit_calendar_outlined, size: 18),
              label: Text(l10n.dashboardAssignDutyForDateAction),
            ),
          ],
        ),
      ),
    );
  }
}
