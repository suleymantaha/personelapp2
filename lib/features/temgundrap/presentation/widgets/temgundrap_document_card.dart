import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapDocumentList extends StatelessWidget {
  const TemgundrapDocumentList({
    required this.documents,
    required this.onOpen,
    required this.onActions,
    super.key,
  });

  final List<TemgundrapDocument> documents;
  final ValueChanged<TemgundrapDocument> onOpen;
  final ValueChanged<TemgundrapDocument> onActions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final twoCol = constraints.maxWidth >= 680 && documents.length > 1;
          if (!twoCol) {
            return Column(
              children: [
                for (final doc in documents)
                  TemgundrapDocumentCard(
                    document: doc,
                    onOpen: () => onOpen(doc),
                    onActions: () => onActions(doc),
                  ),
              ],
            );
          }
          final itemWidth = (constraints.maxWidth - AppSpacing.cardGap) / 2;
          return Wrap(
            spacing: AppSpacing.cardGap,
            runSpacing: 0,
            children: [
              for (final doc in documents)
                SizedBox(
                  width: itemWidth,
                  child: TemgundrapDocumentCard(
                    document: doc,
                    onOpen: () => onOpen(doc),
                    onActions: () => onActions(doc),
                  ),
                ),
            ],
          );
        },
      );
}

class TemgundrapDocumentCard extends StatelessWidget {
  const TemgundrapDocumentCard({
    required this.document,
    required this.onOpen,
    required this.onActions,
    super.key,
  });

  final TemgundrapDocument document;
  final VoidCallback onOpen;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) {
    final force = document.operations.fold<int>(0, (s, o) => s + o.strength.total);
    final vehicles = document.operations.fold<int>(0, (s, o) => s + o.vehicles.length);
    final conflicts = TemgundrapConflictChecker.checkAll(document.operations).length;

    return AppCard(
      key: Key('temgundrap-document-${document.id}'),
      onTap: onOpen,
      trailingAction: IconButton(
        key: Key('temgundrap-actions-${document.id}'),
        tooltip: context.l10n.temgundrapActionsTitle,
        onPressed: onActions,
        icon: const Icon(Icons.more_vert_rounded),
      ),
      child: Padding(
        padding: const EdgeInsets.only(right: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: context.accentSubtleBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    document.isDraft ? Icons.edit_note_rounded : Icons.inventory_2_outlined,
                    color: context.accentOrOlive,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.unitTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.temgundrapDocumentStatsLine(
                          document.operations.length,
                          force,
                          vehicles,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _StatusBadge(isDraft: document.isDraft),
                if (conflicts > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: context.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      context.l10n.temgundrapConflictChipShort(conflicts),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isDraft});
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final color = isDraft ? context.warningColor : context.approvedColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        isDraft ? context.l10n.temgundrapBadgeDraft : context.l10n.temgundrapBadgeArchived,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}
