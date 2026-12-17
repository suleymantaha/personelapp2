import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_day_plan_tiles.dart';

class DashboardDayPlanCard extends StatelessWidget {
  const DashboardDayPlanCard({
    required this.overview,
    required this.showingTomorrow,
    required this.pendingConflictCount,
    required this.isAdmin,
    required this.onSelectTomorrow,
    required this.onPendingTap,
    required this.onExportTomorrowTap,
    required this.onCardTap,
    required this.onUnassignedTap,
    super.key,
  });

  final DashboardOverviewData overview;
  final bool showingTomorrow;
  final int pendingConflictCount;
  final bool isAdmin;
  final ValueChanged<bool> onSelectTomorrow;
  final VoidCallback onPendingTap;
  final VoidCallback onExportTomorrowTap;
  final void Function(DashboardDayPlan plan, DashboardDayCardItem item) onCardTap;
  final ValueChanged<DashboardDayPlan> onUnassignedTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final l10n = context.l10n;
    final plan = showingTomorrow ? overview.tomorrow : overview.today;
    final todayDay = DateFormat('d', 'tr_TR').format(overview.today.date);
    final tomorrowDay = DateFormat('d', 'tr_TR').format(overview.tomorrow.date);
    final tomorrowMissing = overview.tomorrow.missingCount;
    final tomorrowReady = showingTomorrow &&
        overview.tomorrow.activeCardCount > 0 &&
        tomorrowMissing == 0;

    return Container(
      key: const ValueKey('dashboard-day-plan-card'),
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: BoxDecoration(
        color: dark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              DashboardDaySegmentSwitcher(
                showingTomorrow: showingTomorrow,
                todayLabel: l10n.dashboardTabToday(todayDay),
                tomorrowLabel: l10n.dashboardTabTomorrow(tomorrowDay),
                todayDone: overview.today.activeCardCount > 0,
                tomorrowMissingCount: tomorrowMissing,
                onSelectTomorrow: onSelectTomorrow,
              ),
              if (isAdmin && pendingConflictCount > 0)
                _StatusActionPill(
                  key: const ValueKey('dashboard-conflict-pill'),
                  label: l10n.dashboardPendingConflictsNotice(pendingConflictCount),
                  color: context.rejectedColor,
                  onTap: onPendingTap,
                )
              else if (tomorrowReady)
                _StatusActionPill(
                  key: const ValueKey('dashboard-tomorrow-export-pill'),
                  label: l10n.dashboardExportReadyAction,
                  color: context.approvedColor,
                  onTap: onExportTomorrowTap,
                ),
            ],
          ),
          const SizedBox(height: 7),
          if (plan.cards.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.dashboardNoCardsYet,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: context.textSecondary),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < plan.cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    DashboardDayDutyTile(
                      item: plan.cards[i],
                      onTap: () => onCardTap(plan, plan.cards[i]),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 7),
          DashboardProportionalDutyBar(plan: plan),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dashboardLeaveAndTotalSummary(
                    plan.leaveReportCount,
                    overview.activePersonnelCount,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              if (plan.unassignedPersonnel.isNotEmpty)
                InkWell(
                  key: const ValueKey('dashboard-unassigned-pill'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onUnassignedTap(plan),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.pendingColor.withValues(alpha: dark ? 0.16 : 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.pendingColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      l10n.dashboardUnassignedBadge(plan.unassignedPersonnel.length),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: dark ? context.pendingColor : context.warningColor,
                      ),
                    ),
                  ),
                )
              else if (overview.activePersonnelCount > 0)
                Text(
                  l10n.dashboardAllAssignedBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.approvedColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusActionPill extends StatelessWidget {
  const _StatusActionPill({
    required this.label,
    required this.color,
    required this.onTap,
    super.key,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    return Material(
      color: color.withValues(alpha: dark ? 0.16 : 0.11),
      shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.36))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
