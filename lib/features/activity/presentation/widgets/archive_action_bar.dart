import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

/// Compact 3-pill utility row for selecting, combining, and reordering archive cards.
class ArchiveActionBar extends StatelessWidget {
  const ArchiveActionBar({
    required this.onSelect,
    required this.onCombine,
    required this.onReorder,
    super.key,
  });

  final VoidCallback onSelect;
  final VoidCallback onCombine;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _ArchiveActionPill(
              key: const Key('archive-select-visible'),
              icon: Icons.checklist_rounded,
              label: context.l10n.archiveActionSelect,
              onPressed: onSelect,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: _ArchiveActionPill(
              key: const Key('archive-prepare-cards'),
              icon: Icons.playlist_add_check_rounded,
              label: context.l10n.archiveActionCombine,
              onPressed: onCombine,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _ArchiveActionPill(
              key: const Key('archive-reorder-visible'),
              icon: Icons.swap_vert_rounded,
              label: context.l10n.archiveActionReorder,
              onPressed: onReorder,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchiveActionPill extends StatelessWidget {
  const _ArchiveActionPill({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: context.accentOrOlive),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
