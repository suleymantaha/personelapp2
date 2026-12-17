import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_date_navigator.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_mobile_menu.dart';

class ArchiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ArchiveAppBar({
    super.key,
    required this.isAdmin,
    required this.selectionMode,
    required this.reorderMode,
    required this.selectedCount,
    required this.dayActivityIds,
    required this.allSelected,
    required this.hasManualOrder,
    required this.isSelectedToday,
    required this.selectedDate,
    required this.onClearSelection,
    required this.onResetManualOrder,
    required this.onCloseReorder,
    required this.onToggleSelectAll,
    required this.onExportSelected,
    required this.onStartSelection,
    required this.onPrepareOutput,
    required this.onExportDay,
    required this.onReturnToday,
    required this.onToggleReorder,
    required this.onShowConflictAudit,
    required this.onPickDate,
    required this.onDateSelected,
  });

  final bool isAdmin;
  final bool selectionMode;
  final bool reorderMode;
  final int selectedCount;
  final Set<int> dayActivityIds;
  final bool allSelected;
  final bool hasManualOrder;
  final bool isSelectedToday;
  final DateTime selectedDate;
  final VoidCallback onClearSelection;
  final VoidCallback onResetManualOrder;
  final VoidCallback onCloseReorder;
  final VoidCallback onToggleSelectAll;
  final VoidCallback onExportSelected;
  final VoidCallback onStartSelection;
  final VoidCallback onPrepareOutput;
  final VoidCallback onExportDay;
  final VoidCallback onReturnToday;
  final VoidCallback onToggleReorder;
  final VoidCallback onShowConflictAudit;
  final VoidCallback onPickDate;
  final ValueChanged<DateTime> onDateSelected;

  void _handleMobileAction(String action) {
    switch (action) {
      case 'prepare-output':
        onPrepareOutput();
      case 'export':
        onExportDay();
      case 'select':
        onStartSelection();
      case 'today':
        onReturnToday();
      case 'reorder':
        onToggleReorder();
      case 'reset-order':
        onResetManualOrder();
      case 'audit':
        onShowConflictAudit();
      case 'date':
        onPickDate();
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 58);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: context.colorScheme.surface,
      foregroundColor: context.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleSpacing: selectionMode ? null : 0,
      leading: selectionMode
          ? IconButton(
              key: const Key('activity-selection-close'),
              icon: const Icon(Icons.close),
              tooltip: context.l10n.activityArchiveCloseSelection,
              onPressed: onClearSelection,
            )
          : const AppBackButton(),
      title: Text(
        selectionMode
            ? context.l10n.activityArchiveSelectedCount(selectedCount)
            : reorderMode
                ? context.l10n.activityArchiveMoveCards
                : (isAdmin
                    ? context.l10n.activityArchiveTitle
                    : context.l10n.activityArchiveTeamTitle),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
      actions: [
        if (reorderMode && context.isMobile) ...[
          if (hasManualOrder)
            TextButton(
              onPressed: onResetManualOrder,
              child: Text(context.l10n.archiveBatchResetShort),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.tonal(
              key: const Key('archive-reorder-close'),
              onPressed: onCloseReorder,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(context.l10n.archiveReorderDoneButton),
            ),
          ),
        ],
        if (selectionMode) ...[
          FilledButton.tonal(
            key: const Key('activity-selection-toggle-all'),
            onPressed: dayActivityIds.isEmpty ? null : onToggleSelectAll,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              allSelected
                  ? context.l10n.archiveClearSelection
                  : context.l10n.archiveSelectAll,
            ),
          ),
          IconButton(
            key: const Key('activity-selection-export'),
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: context.l10n.activityArchiveExportSelectedTooltip,
            onPressed: onExportSelected,
          ),
        ] else if (!context.isMobile)
          TextButton.icon(
            key: const Key('activity-selection-start'),
            onPressed: onStartSelection,
            icon: const Icon(Icons.checklist),
            label: Text(context.l10n.activityArchiveSelectButton),
          ),
        if (!selectionMode && context.isMobile)
          ArchiveMobileMenu(
            reorderMode: reorderMode,
            hasManualOrder: hasManualOrder,
            isSelectedToday: isSelectedToday,
            isAdmin: isAdmin,
            onAction: _handleMobileAction,
          ),
        if (!selectionMode && !context.isMobile) ...[
          IconButton(
            key: const Key('activity-prepare-output'),
            tooltip: context.l10n.activityArchivePrepareOutputTitle,
            icon: const Icon(Icons.playlist_add_check_rounded),
            onPressed: onPrepareOutput,
          ),
          IconButton(
            key: const Key('activity-archive-export'),
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: context.l10n.activityArchiveExportPrintTitle,
            onPressed: onExportDay,
          ),
          if (!isSelectedToday)
            IconButton(
              icon: const Icon(Icons.today),
              tooltip: context.l10n.activityArchiveReturnToday,
              onPressed: onReturnToday,
            ),
          IconButton(
            key: Key(
              reorderMode ? 'archive-reorder-close' : 'activity-reorder-toggle',
            ),
            icon: Icon(
              reorderMode ? Icons.close : Icons.swap_vert_rounded,
            ),
            tooltip: reorderMode
                ? context.l10n.activityArchiveFinishReorder
                : context.l10n.activityArchiveMoveCards,
            onPressed: onToggleReorder,
          ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.fact_check_outlined),
              tooltip: context.l10n.activityArchiveAuditTitle,
              onPressed: onShowConflictAudit,
            ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: context.l10n.activityArchiveFilterByDate,
            onPressed: onPickDate,
          ),
        ],
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(58),
        child: ArchiveDateNavigator(
          selectedDate: selectedDate,
          activityCount: dayActivityIds.length,
          onDateSelected: onDateSelected,
          onCalendarTap: onPickDate,
        ),
      ),
    );
  }
}
