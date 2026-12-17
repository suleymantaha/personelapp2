import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';

class DashboardDaySegmentSwitcher extends StatelessWidget {
  const DashboardDaySegmentSwitcher({
    required this.showingTomorrow,
    required this.todayLabel,
    required this.tomorrowLabel,
    required this.todayDone,
    required this.tomorrowMissingCount,
    required this.onSelectTomorrow,
    super.key,
  });

  final bool showingTomorrow;
  final String todayLabel;
  final String tomorrowLabel;
  final bool todayDone;
  final int tomorrowMissingCount;
  final ValueChanged<bool> onSelectTomorrow;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: dark ? AppColors.backgroundDark : AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SegmentChip(
              key: const ValueKey('dashboard-tab-today'),
              active: !showingTomorrow,
              label: todayDone ? '$todayLabel ✓' : todayLabel,
              onTap: () => onSelectTomorrow(false),
            ),
            const SizedBox(width: 2),
            _SegmentChip(
              key: const ValueKey('dashboard-tab-tomorrow'),
              active: showingTomorrow,
              label: tomorrowLabel,
              badge: tomorrowMissingCount > 0
                  ? l10n.dashboardMissingCardsBadge(tomorrowMissingCount)
                  : null,
              onTap: () => onSelectTomorrow(true),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.active,
    required this.label,
    required this.onTap,
    this.badge,
    super.key,
  });

  final bool active;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    return Material(
      color: active
          ? (dark ? AppColors.surfaceContainerHighDark : AppColors.surfaceLight)
          : AppColors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: active ? context.textPrimary : context.textSecondary,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: context.pendingColor.withValues(alpha: dark ? 0.22 : 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: dark ? context.pendingColor : context.warningColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardDayDutyTile extends StatelessWidget {
  const DashboardDayDutyTile({
    required this.item,
    required this.onTap,
    super.key,
  });

  final DashboardDayCardItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final color = DutyColorPalette.colorFor(item.title, isDark: dark);
    final bg = item.isMissing
        ? color.withValues(alpha: dark ? 0.06 : 0.04)
        : color.withValues(alpha: dark ? 0.16 : 0.10);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('dashboard-day-card-${item.title}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 78, maxWidth: 112),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: item.isMissing ? 0.45 : 0.35),
              width: item.isMissing ? 1.2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.isMissing
                    ? context.l10n.dashboardAddCardShort
                    : '${item.personnelCount}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: item.isMissing ? 14 : 18,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: item.isMissing ? context.textSecondary : context.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardProportionalDutyBar extends StatelessWidget {
  const DashboardProportionalDutyBar({required this.plan, super.key});

  final DashboardDayPlan plan;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final filled = plan.cards.where((c) => !c.isMissing && c.personnelCount > 0).toList();
    final total = filled.fold<int>(0, (s, c) => s + c.personnelCount) +
        plan.leaveReportCount +
        plan.unassignedPersonnel.length;

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 7,
        color: dark ? AppColors.backgroundDark : AppColors.backgroundSecondaryLight,
        child: total == 0
            ? const SizedBox.expand()
            : Row(
                children: [
                  for (final card in filled)
                    Expanded(
                      flex: card.personnelCount,
                      child: Container(
                        margin: const EdgeInsets.only(right: 1.5),
                        color: DutyColorPalette.colorFor(card.title, isDark: dark),
                      ),
                    ),
                  if (plan.leaveReportCount > 0)
                    Expanded(
                      flex: plan.leaveReportCount,
                      child: Container(
                        margin: const EdgeInsets.only(right: 1.5),
                        color: context.textMuted.withValues(alpha: 0.65),
                      ),
                    ),
                  if (plan.unassignedPersonnel.isNotEmpty)
                    Expanded(
                      flex: plan.unassignedPersonnel.length,
                      child: Container(
                        color: context.cardBorderColor.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
