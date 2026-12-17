import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';

class ArchiveMobileMenu extends StatelessWidget {
  const ArchiveMobileMenu({
    super.key,
    required this.reorderMode,
    required this.hasManualOrder,
    required this.isSelectedToday,
    required this.isAdmin,
    required this.onAction,
  });

  final bool reorderMode;
  final bool hasManualOrder;
  final bool isSelectedToday;
  final bool isAdmin;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: context.l10n.activityArchiveMenuTooltip,
      icon: const Icon(Icons.more_vert_rounded),
      elevation: 5,
      shadowColor: context.shadowColor,
      surfaceTintColor: context.colorScheme.surface,
      shape: modernPopupShape(context),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 320),
      onSelected: onAction,
      itemBuilder: (context) => [
        ModernMenuHeader<String>(
          title: context.l10n.activityArchiveMenuHeader,
          subtitle: context.l10n.activityArchiveMenuSubtitle,
          icon: Icons.inventory_2_outlined,
        ),
        const PopupMenuDivider(),
        ModernPopupMenuItem(
          option: ModernActionOption(
            value: 'prepare-output',
            title: context.l10n.activityArchivePrepareOutputTitle,
            subtitle: context.l10n.activityArchivePrepareOutputSubtitle,
            icon: Icons.playlist_add_check_rounded,
          ),
        ),
        ModernPopupMenuItem(
          key: const Key('archive-export-day'),
          option: ModernActionOption(
            value: 'export',
            title: context.l10n.activityArchiveExportDayTitle,
            subtitle: context.l10n.activityArchiveExportPrintSubtitle,
            icon: Icons.ios_share_rounded,
          ),
        ),
        ModernPopupMenuItem(
          option: ModernActionOption(
            value: 'select',
            title: context.l10n.activityArchiveSelectOptionTitle,
            subtitle: context.l10n.activityArchiveSelectOptionSubtitle,
            icon: Icons.checklist_rounded,
          ),
        ),
        ModernPopupMenuItem(
          option: ModernActionOption(
            value: 'reorder',
            title: reorderMode
                ? context.l10n.activityArchiveFinishReorder
                : context.l10n.activityArchiveMoveCards,
            subtitle: reorderMode
                ? context.l10n.activityArchiveExitReorderSubtitle
                : context.l10n.activityArchiveMoveCardsSubtitle,
            icon:
                reorderMode ? Icons.check_rounded : Icons.swap_vert_rounded,
          ),
        ),
        if (hasManualOrder)
          ModernPopupMenuItem(
            option: ModernActionOption(
              value: 'reset-order',
              title: context.l10n.activityArchiveResetOrder,
              subtitle: context.l10n.activityArchiveResetOrderSubtitle,
              icon: Icons.restart_alt_rounded,
            ),
          ),
        if (!isSelectedToday)
          ModernPopupMenuItem(
            option: ModernActionOption(
              value: 'today',
              title: context.l10n.activityArchiveReturnToday,
              subtitle: context.l10n.activityArchiveReturnTodaySubtitle,
              icon: Icons.today_rounded,
            ),
          ),
        if (isAdmin)
          ModernPopupMenuItem(
            option: ModernActionOption(
              value: 'audit',
              title: context.l10n.activityArchiveAuditTitle,
              subtitle: context.l10n.activityArchiveAuditSubtitle,
              icon: Icons.fact_check_outlined,
            ),
          ),
        ModernPopupMenuItem(
          option: ModernActionOption(
            value: 'date',
            title: context.l10n.activityArchiveFilterByDate,
            subtitle: context.l10n.activityArchiveFilterByDateSubtitle,
            icon: Icons.calendar_today_rounded,
          ),
        ),
      ],
    );
  }
}
