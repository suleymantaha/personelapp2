import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/personnel/domain/personnel_import_draft.dart';

class BulkPersonnelPreviewCard extends StatelessWidget {
  const BulkPersonnelPreviewCard({
    required this.index,
    required this.rowId,
    required this.squadSyncVersion,
    required this.item,
    required this.squads,
    required this.matchingPeople,
    required this.needsDecision,
    required this.isDuplicate,
    required this.isExpanded,
    required this.saving,
    required this.onExpansionChanged,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final int index;
  final int rowId;
  final int squadSyncVersion;
  final PersonnelImportDraft item;
  final List<TimTableData> squads;
  final List<PersonelTableData> matchingPeople;
  final bool needsDecision;
  final bool isDuplicate;
  final bool isExpanded;
  final bool saving;
  final ValueChanged<bool> onExpansionChanged;
  final VoidCallback onRemove;
  final ValueChanged<PersonnelImportDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final rankValue = item.rank.trim().isEmpty ? null : item.rank;
    final rankOptions = [
      if (rankValue != null && !kAskeriRutbeler.contains(rankValue)) rankValue,
      ...kAskeriRutbeler,
    ];
    final validSquadId =
        squads.any((s) => s.id == item.squadId) ? item.squadId : null;

    return Card(
      key: Key('bulk-personnel-preview-$index'),
      child: ExpansionTile(
        initiallyExpanded: isExpanded || !item.isValid || needsDecision,
        onExpansionChanged: onExpansionChanged,
        title: Text(
          item.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          needsDecision
              ? context.l10n.bulkPersonnelNeedsIdentityDecision
              : isDuplicate
                  ? context.l10n.bulkPersonnelDuplicateWillSkip
                  : item.rank.isEmpty
                      ? context.l10n.bulkPersonnelRankRequired
                      : item.rank,
        ),
        trailing: IconButton(
          tooltip: context.l10n.bulkPersonnelRemoveTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: onRemove,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          0,
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
        ),
        children: [
          if (matchingPeople.isNotEmpty)
            DropdownButtonFormField<String>(
              key: Key('bulk-personnel-identity-$index'),
              initialValue: item.existingPersonnelId != null
                  ? 'update:${item.existingPersonnelId}'
                  : item.allowDuplicate
                      ? 'new'
                      : item.skip
                          ? 'skip'
                          : 'auto',
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.bulkPersonnelIdentityDecisionLabel,
              ),
              items: [
                DropdownMenuItem(
                  value: 'auto',
                  child: Text(context.l10n.bulkPersonnelDecisionAuto),
                ),
                DropdownMenuItem(
                  value: 'new',
                  child: Text(context.l10n.bulkPersonnelDecisionNew),
                ),
                DropdownMenuItem(
                  value: 'skip',
                  child: Text(context.l10n.bulkPersonnelDecisionSkip),
                ),
                ...matchingPeople.map(
                  (p) => DropdownMenuItem(
                    value: 'update:${p.id}',
                    child: Text(
                      context.l10n.bulkPersonnelDecisionUpdate(
                        p.id,
                        p.rutbe,
                        p.birlik,
                        p.aktif ? '' : context.l10n.bulkPersonnelPassiveSuffix,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: saving
                  ? null
                  : (value) {
                      if (value == null) return;
                      onChanged(
                        item.copyWith(
                          existingPersonnelId: value.startsWith('update:')
                              ? int.parse(value.substring(7))
                              : null,
                          clearIdentity: !value.startsWith('update:'),
                          allowDuplicate: value == 'new',
                          skip: value == 'skip',
                        ),
                      );
                    },
            ),
          TextFormField(
            key: Key('bulk-personnel-name-$index'),
            initialValue: item.name,
            decoration: InputDecoration(
              labelText: context.l10n.bulkPersonnelNameLabel,
            ),
            onChanged: (value) => onChanged(item.copyWith(name: value)),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            menuMaxHeight: modernDropdownMenuMaxHeight(context),
            borderRadius: modernDropdownBorderRadius,
            dropdownColor: modernDropdownColor(context),
            key: Key('bulk-personnel-rank-$index'),
            initialValue: rankValue,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.l10n.bulkPersonnelRankLabel,
            ),
            items: rankOptions
                .map((rank) => DropdownMenuItem(value: rank, child: Text(rank)))
                .toList(),
            onChanged: (value) {
              if (value != null) onChanged(item.copyWith(rank: value));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          KeyedSubtree(
            key: ValueKey('bulk-personnel-unit-sync-$rowId-$squadSyncVersion'),
            child: TextFormField(
              key: Key('bulk-personnel-unit-$index'),
              initialValue: item.unit,
              decoration: InputDecoration(
                labelText: context.l10n.bulkPersonnelUnitLabel,
              ),
              onChanged: (value) => onChanged(item.copyWith(unit: value)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          KeyedSubtree(
            key: ValueKey('bulk-personnel-squad-sync-$rowId-$squadSyncVersion'),
            child: DropdownButtonFormField<int?>(
              menuMaxHeight: modernDropdownMenuMaxHeight(context),
              borderRadius: modernDropdownBorderRadius,
              dropdownColor: modernDropdownColor(context),
              key: Key('bulk-personnel-squad-$index'),
              initialValue: validSquadId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.bulkPersonnelSquadLabel,
              ),
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(context.l10n.bulkPersonnelOutsideSquad),
                ),
                ...squads.map(
                  (squad) => DropdownMenuItem<int?>(
                    value: squad.id,
                    child: Text(squad.timAdi),
                  ),
                ),
              ],
              onChanged: (value) => onChanged(
                item.copyWith(
                  squadId: value,
                  clearSquad: value == null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
