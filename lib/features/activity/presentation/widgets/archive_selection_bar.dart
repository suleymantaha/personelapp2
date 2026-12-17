import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';

Future<DateTime?> pickArchiveFilterDate(
  BuildContext context,
  DateTime initialDate,
) {
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(initialDate.year < 2020 ? initialDate.year : 2020),
    lastDate: DateTime(
      initialDate.year > 2100 ? initialDate.year : 2100,
      12,
      31,
    ),
  );
}

class ArchiveSelectionBar extends StatelessWidget {
  const ArchiveSelectionBar({
    super.key,
    required this.selectedCount,
    required this.onExportToTemgundrap,
    required this.onExportSelected,
  });

  final int selectedCount;
  final VoidCallback onExportToTemgundrap;
  final VoidCallback onExportSelected;

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedCount > 0;
    return NizamStickyActionBar(
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: OutlinedButton.icon(
              key: const Key('activity-selection-temgundrap'),
              onPressed: hasSelection ? onExportToTemgundrap : null,
              icon: const Icon(Icons.assignment_outlined, size: 18),
              label: Text(
                context.l10n.activityArchiveExportToTemgundrap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: FilledButton.icon(
              key: const Key('archive-export-selected'),
              onPressed: hasSelection ? onExportSelected : null,
              icon: const Icon(Icons.ios_share_rounded, size: 18),
              label: Text(
                hasSelection
                    ? context.l10n.archiveExportSelectedCount(selectedCount)
                    : context.l10n.activityArchiveExportSelectedButton,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DailyBatchHeroButton extends StatelessWidget {
  const DailyBatchHeroButton({
    required this.title,
    required this.onTap,
    super.key,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: cs.primaryContainer.withValues(alpha: dark ? 0.65 : 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: cs.primary.withValues(alpha: dark ? 0.55 : 0.38),
          width: 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(Icons.layers_rounded, size: 20, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: cs.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
