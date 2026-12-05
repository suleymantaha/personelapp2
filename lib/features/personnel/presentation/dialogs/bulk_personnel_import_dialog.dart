import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/personnel/domain/personnel_import_draft.dart';

Future<PersonnelImportResult?> showBulkPersonnelImportDialog(
  BuildContext context,
) {
  return showDialog<PersonnelImportResult>(
    context: context,
    builder: (context) => const BulkPersonnelImportDialog(),
  );
}

class BulkPersonnelImportDialog extends ConsumerStatefulWidget {
  const BulkPersonnelImportDialog({super.key});

  @override
  ConsumerState<BulkPersonnelImportDialog> createState() =>
      _BulkPersonnelImportDialogState();
}

class _BulkPersonnelImportDialogState
    extends ConsumerState<BulkPersonnelImportDialog> {
  final _textController = TextEditingController();
  List<PersonnelImportDraft> _items = [];
  List<BulkParseIssue> _issues = [];
  int? _selectedSquadId;
  bool _previewReady = false;
  bool _saving = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _parse() {
    final result = BulkTextParser.parsePersonnelList(_textController.text);
    final squads = ref.read(allSquadsProvider).valueOrNull ?? [];
    final selectedSquad = squads
        .where((squad) => squad.id == _selectedSquadId)
        .firstOrNull;
    final initialUnit = selectedSquad == null
        ? ''
        : MilitaryStructureHelper.getBolukName(selectedSquad.timAdi);
    setState(() {
      _items = result.personnel
          .map(
            (item) => PersonnelImportDraft(
              name: item.rawName,
              rank: item.rawRank,
              unit: initialUnit,
              squadId: _selectedSquadId,
              sourceLineNumber: item.sourceLineNumber,
            ),
          )
          .toList(growable: false);
      _issues = result.issues;
      _previewReady = true;
    });
  }

  void _updateItem(int index, PersonnelImportDraft item) {
    setState(() {
      _items = List.of(_items)..[index] = item;
    });
  }

  Future<void> _save() async {
    if (_items.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final entries = _items
          .map(
            (item) => PersonnelImportEntry(
              adSoyad: item.name,
              rutbe: item.rank,
              birlik: item.unit,
              timId: item.squadId,
              existingPersonnelId: item.existingPersonnelId,
              allowDuplicate: item.allowDuplicate,
              skip: item.skip,
            ),
          )
          .toList(growable: false);
      final result = await ref
          .read(personnelRepositoryProvider)
          .importPersonnelBatch(
            entries,
            kayitTarihi: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          );
      ref.invalidate(allPersonnelProvider);
      if (mounted) Navigator.of(context).pop(result);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.bulkPersonnelErrorSaveFailed(error.toString()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<PersonelTableData> _matchingPeople(
    PersonnelImportDraft item,
    List<PersonelTableData> people,
  ) => people
      .where(
        (p) =>
            BulkImportLearningService.normalizeName(p.adSoyad) ==
            BulkImportLearningService.normalizeName(item.name),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final squads = ref.watch(allSquadsProvider).valueOrNull ?? [];
    final existingPersonnel =
        ref.watch(historicalPersonnelProvider).valueOrNull ?? const [];
    final unknownRankCount = _items
        .where((item) => item.rank.trim().isEmpty)
        .length;
    final invalidCount = _items.where((item) => !item.isValid).length;
    final seenKeys = existingPersonnel
        .map(
          (person) => personnelImportKey(
            name: person.adSoyad,
            rank: person.rutbe,
            unit: person.birlik,
            teamId: person.timId,
          ),
        )
        .toSet();
    final existingKeys = Set<String>.of(seenKeys);
    bool needsDecision(PersonnelImportDraft item) {
      if (item.skip ||
          item.allowDuplicate ||
          item.existingPersonnelId != null) {
        return false;
      }
      final matches = _matchingPeople(item, existingPersonnel);
      return matches.length > 1 ||
          (matches.isNotEmpty &&
              !existingKeys.contains(
                personnelImportKey(
                  name: item.name,
                  rank: item.rank,
                  unit: item.unit,
                  teamId: item.squadId,
                ),
              ));
    }

    final identityDecisionCount = _items.where(needsDecision).length;
    final duplicateIndexes = <int>{};
    for (final entry in _items.asMap().entries) {
      if (!entry.value.skip &&
          !entry.value.allowDuplicate &&
          entry.value.existingPersonnelId == null &&
          !seenKeys.add(
            personnelImportKey(
              name: entry.value.name,
              rank: entry.value.rank,
              unit: entry.value.unit,
              teamId: entry.value.squadId,
            ),
          )) {
        duplicateIndexes.add(entry.key);
      }
    }

    return PopScope(
      canPop: !_saving,
      child: AbsorbPointer(
        absorbing: _saving,
        child: AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.content_paste_go_rounded),
              const SizedBox(width: AppSpacing.iconTextGap),
              Expanded(child: Text(context.l10n.bulkPersonnelImportTitle)),
            ],
          ),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('bulk-personnel-text-field'),
                    controller: _textController,
                    minLines: 6,
                    maxLines: 10,
                    decoration: InputDecoration(
                      labelText: context.l10n.bulkPersonnelInputLabel,
                      hintText:
                          '1. J.Asb.Çvş. Ahmet YILMAZ\n'
                          '2. J.Uzm.Çvş. Mehmet DEMİR',
                      alignLabelWithHint: true,
                    ),
                    onChanged: (_) {
                      setState(() => _previewReady = false);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<int?>(
                    menuMaxHeight: modernDropdownMenuMaxHeight(context),
                    borderRadius: modernDropdownBorderRadius,
                    dropdownColor: modernDropdownColor(context),
                    key: const Key('bulk-personnel-squad-field'),
                    initialValue: _selectedSquadId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.bulkPersonnelTargetSquadLabel,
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
                    onChanged: (value) => setState(() {
                      _selectedSquadId = value;
                      final selectedSquad = squads
                          .where((squad) => squad.id == value)
                          .firstOrNull;
                      final unit = selectedSquad == null
                          ? ''
                          : MilitaryStructureHelper.getBolukName(
                              selectedSquad.timAdi,
                            );
                      _items = [
                        for (final item in _items)
                          item.copyWith(
                            squadId: value,
                            clearSquad: value == null,
                            unit: unit,
                          ),
                      ];
                    }),
                  ),
                  if (_previewReady) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.l10n.bulkPersonnelCountFound(_items.length),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (unknownRankCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          context.l10n.bulkPersonnelUnknownRankCount(unknownRankCount),
                          style: TextStyle(color: context.pendingColor),
                        ),
                      ),
                    if (_issues.any((issue) => issue.isBlocking))
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          context.l10n.bulkPersonnelUnreadableLines(
                            _issues.where((issue) => issue.isBlocking).length,
                          ),
                          style: TextStyle(color: context.rejectedColor),
                        ),
                      ),
                    if (duplicateIndexes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          context.l10n.bulkPersonnelDuplicatesSkipped(duplicateIndexes.length),
                          style: TextStyle(color: context.pendingColor),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    ..._items.asMap().entries.map(
                      (entry) => Card(
                        key: Key('bulk-personnel-preview-${entry.key}'),
                        child: ExpansionTile(
                          initiallyExpanded:
                              !entry.value.isValid ||
                              needsDecision(entry.value),
                          title: Text(
                            entry.value.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            needsDecision(entry.value)
                                ? context.l10n.bulkPersonnelNeedsIdentityDecision
                                : duplicateIndexes.contains(entry.key)
                                ? context.l10n.bulkPersonnelDuplicateWillSkip
                                : entry.value.rank.isEmpty
                                ? context.l10n.bulkPersonnelRankRequired
                                : entry.value.rank,
                          ),
                          trailing: IconButton(
                            tooltip: context.l10n.bulkPersonnelRemoveTooltip,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() {
                              _items = List.of(_items)..removeAt(entry.key);
                            }),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            AppSpacing.cardPadding,
                            0,
                            AppSpacing.cardPadding,
                            AppSpacing.cardPadding,
                          ),
                          children: [
                            if (_matchingPeople(
                              entry.value,
                              existingPersonnel,
                            ).isNotEmpty)
                              DropdownButtonFormField<String>(
                                key: Key(
                                  'bulk-personnel-identity-${entry.key}',
                                ),
                                initialValue:
                                    entry.value.existingPersonnelId != null
                                    ? 'update:${entry.value.existingPersonnelId}'
                                    : entry.value.allowDuplicate
                                    ? 'new'
                                    : entry.value.skip
                                    ? 'skip'
                                    : 'auto',
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: context.l10n.bulkPersonnelIdentityDecisionLabel,
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'auto',
                                    child: Text(
                                      context.l10n.bulkPersonnelDecisionAuto,
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'new',
                                    child: Text(context.l10n.bulkPersonnelDecisionNew),
                                  ),
                                  DropdownMenuItem(
                                    value: 'skip',
                                    child: Text(context.l10n.bulkPersonnelDecisionSkip),
                                  ),
                                  ..._matchingPeople(
                                    entry.value,
                                    existingPersonnel,
                                  ).map(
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
                                onChanged: _saving
                                    ? null
                                    : (value) {
                                        if (value == null) return;
                                        _updateItem(
                                          entry.key,
                                          entry.value.copyWith(
                                            existingPersonnelId:
                                                value.startsWith('update:')
                                                ? int.parse(value.substring(7))
                                                : null,
                                            clearIdentity: !value.startsWith(
                                              'update:',
                                            ),
                                            allowDuplicate: value == 'new',
                                            skip: value == 'skip',
                                          ),
                                        );
                                      },
                              ),
                            TextFormField(
                              key: Key('bulk-personnel-name-${entry.key}'),
                              initialValue: entry.value.name,
                              decoration: InputDecoration(
                                labelText: context.l10n.bulkPersonnelNameLabel,
                              ),
                              onChanged: (value) => _updateItem(
                                entry.key,
                                entry.value.copyWith(name: value),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              menuMaxHeight: modernDropdownMenuMaxHeight(
                                context,
                              ),
                              borderRadius: modernDropdownBorderRadius,
                              dropdownColor: modernDropdownColor(context),
                              key: Key('bulk-personnel-rank-${entry.key}'),
                              initialValue: entry.value.rank.isEmpty
                                  ? null
                                  : entry.value.rank,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: context.l10n.bulkPersonnelRankLabel,
                              ),
                              items: kAskeriRutbeler
                                  .map(
                                    (rank) => DropdownMenuItem(
                                      value: rank,
                                      child: Text(rank),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _updateItem(
                                    entry.key,
                                    entry.value.copyWith(rank: value),
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextFormField(
                              key: Key('bulk-personnel-unit-${entry.key}'),
                              initialValue: entry.value.unit,
                              decoration: InputDecoration(
                                labelText: context.l10n.bulkPersonnelUnitLabel,
                              ),
                              onChanged: (value) => _updateItem(
                                entry.key,
                                entry.value.copyWith(unit: value),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<int?>(
                              menuMaxHeight: modernDropdownMenuMaxHeight(
                                context,
                              ),
                              borderRadius: modernDropdownBorderRadius,
                              dropdownColor: modernDropdownColor(context),
                              key: Key('bulk-personnel-squad-${entry.key}'),
                              initialValue: entry.value.squadId,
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
                              onChanged: (value) => _updateItem(
                                entry.key,
                                entry.value.copyWith(
                                  squadId: value,
                                  clearSquad: value == null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: Text(context.l10n.commonCancel),
            ),
            if (!_previewReady)
              FilledButton.icon(
                key: const Key('bulk-personnel-preview-button'),
                onPressed: _textController.text.trim().isEmpty ? null : _parse,
                icon: const Icon(Icons.preview_outlined),
                label: Text(context.l10n.bulkPersonnelPreviewAction),
              )
            else
              FilledButton.icon(
                key: const Key('bulk-personnel-save-button'),
                onPressed:
                    _items.isEmpty ||
                        invalidCount > 0 ||
                        identityDecisionCount > 0 ||
                        _saving
                    ? null
                    : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_add_alt_1_rounded),
                label: Text(
                  _saving
                      ? context.l10n.bulkPersonnelSavingAction
                      : context.l10n.bulkPersonnelSaveAction,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
