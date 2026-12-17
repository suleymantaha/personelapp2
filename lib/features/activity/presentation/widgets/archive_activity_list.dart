import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_action_bar.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_selection_bar.dart';

class ArchiveActivityList extends StatelessWidget {
  const ArchiveActivityList({
    super.key,
    required this.ordered,
    required this.selectedDate,
    required this.isSelectedToday,
    required this.selectionMode,
    required this.reorderMode,
    required this.cardBuilder,
    required this.onReturnToday,
    required this.onOpenDailyBatchEmpty,
    required this.onOpenDailyBatchWithList,
    required this.onSelectMode,
    required this.onCombine,
    required this.onReorderMode,
    required this.onReorderItem,
  });

  final List<GunlukFaaliyetTableData> ordered;
  final DateTime selectedDate;
  final bool isSelectedToday;
  final bool selectionMode;
  final bool reorderMode;
  final Widget Function(GunlukFaaliyetTableData activity) cardBuilder;
  final VoidCallback onReturnToday;
  final VoidCallback onOpenDailyBatchEmpty;
  final VoidCallback onOpenDailyBatchWithList;
  final VoidCallback onSelectMode;
  final VoidCallback onCombine;
  final VoidCallback onReorderMode;
  final void Function(int oldIndex, int newIndex) onReorderItem;

  @override
  Widget build(BuildContext context) {
    if (ordered.isEmpty) {
      final formattedDate = DateFormat('dd.MM.yyyy').format(selectedDate);
      return Center(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: Icons.inventory_2_outlined,
            title: context.l10n.activityArchiveNoRecordsFound(formattedDate),
            action: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (!isSelectedToday)
                  OutlinedButton.icon(
                    onPressed: onReturnToday,
                    icon: const Icon(Icons.today_rounded, size: 18),
                    label: Text(context.l10n.activityArchiveReturnToday),
                  ),
                FilledButton.tonalIcon(
                  key: const Key('archive-daily-batch'),
                  onPressed: onOpenDailyBatchEmpty,
                  icon: const Icon(Icons.layers_outlined, size: 18),
                  label: Text(context.l10n.dailyBatchTitle),
                ),
              ],
            ),
          ),
        ),
      );
    }

    const listPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!selectionMode && !reorderMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: DailyBatchHeroButton(
              key: const Key('archive-daily-batch'),
              title: context.l10n.dailyBatchTitle,
              onTap: onOpenDailyBatchWithList,
            ),
          ),
        if (!selectionMode && !reorderMode)
          ArchiveActionBar(
            onSelect: onSelectMode,
            onCombine: onCombine,
            onReorder: onReorderMode,
          ),
        if (reorderMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: AppNoticeBanner(
              icon: Icons.swap_vert_rounded,
              message: context.l10n.activityArchiveReorderHint,
            ),
          ),
        Expanded(
          child: reorderMode
              ? ReorderableListView.builder(
                  key: const Key('activity-reorder-list'),
                  padding: listPadding,
                  buildDefaultDragHandles: false,
                  itemCount: ordered.length,
                  onReorderItem: onReorderItem,
                  itemBuilder: (context, index) {
                    final act = ordered[index];
                    return Row(
                      key: ValueKey<int>(act.id),
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(child: cardBuilder(act)),
                      ],
                    );
                  },
                )
              : ListView.builder(
                  padding: listPadding,
                  itemCount: ordered.length,
                  itemBuilder: (context, index) => cardBuilder(ordered[index]),
                ),
        ),
      ],
    );
  }
}
