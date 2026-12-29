import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/personnel/domain/personnel_import_draft.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/bulk_personnel_preview_card.dart';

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
  List<({int id, PersonnelImportDraft draft})> _rows = [];
  final Set<int> _expandedRowIds = {};
  int _nextRowId = 0;
  int _squadSyncVersion = 0;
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
    final selectedSquad =
        squads.where((squad) => squad.id == _selectedSquadId).firstOrNull;
    final initialUnit = selectedSquad == null
        ? ''
        : MilitaryStructureHelper.getBolukName(selectedSquad.timAdi);
    setState(() {
      _rows = result.personnel
          .map(
            (item) => (
              id: _nextRowId++,
              draft: PersonnelImportDraft(
                name: item.rawName,
                rank: item.rawRank,
                unit: initialUnit,
                squadId: _selectedSquadId,
                sourceLineNumber: item.sourceLineNumber,
              ),
            ),
          )
          .toList(growable: false);
      _issues = result.issues;
      _previewReady = true;
    });
  }

  void _updateItem(int index, PersonnelImportDraft item) {
    setState(() {
      _rows = List.of(_rows)..[index] = (id: _rows[index].id, draft: item);
    });
  }

  Future<void> _save() async {
    if (_rows.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final entries = _rows
          .map(
            (row) => PersonnelImportEntry(
              adSoyad: row.draft.name,
              rutbe: row.draft.rank,
              birlik: row.draft.unit,
              timId: row.draft.squadId,
              existingPersonnelId: row.draft.existingPersonnelId,
              allowDuplicate: row.draft.allowDuplicate,
              skip: row.draft.skip,
            ),
          )
          .toList(growable: false);
      final result =
          await ref.read(personnelRepositoryProvider).importPersonnelBatch(
                entries,
                kayitTarihi: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              );
      if (!mounted) return;
      ref.invalidate(allPersonnelProvider);
      Navigator.of(context).pop(result);
    } catch (error) {
      if (mounted) {
        AppNotifications.error(
          context.l10n.bulkPersonnelErrorSaveFailed(error.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<PersonelTableData> _matchingPeople(
    PersonnelImportDraft item,
    List<PersonelTableData> people,
  ) =>
      people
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
    final items = [for (final row in _rows) row.draft];
    final unknownRankCount =
        items.where((item) => item.rank.trim().isEmpty).length;
    final invalidCount = items.where((item) => !item.isValid).length;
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

    final identityDecisionCount = items.where(needsDecision).length;
    final duplicateIndexes = <int>{};
    for (final entry in items.asMap().entries) {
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
                      hintText: context.l10n.bulkPersonnelSampleHint,
                      alignLabelWithHint: true,
                    ),
                    onChanged: (_) => setState(() => _previewReady = false),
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
                      _squadSyncVersion++;
                      final selectedSquad = squads
                          .where((squad) => squad.id == value)
                          .firstOrNull;
                      final unit = selectedSquad == null
                          ? ''
                          : MilitaryStructureHelper.getBolukName(
                              selectedSquad.timAdi,
                            );
                      _rows = [
                        for (final row in _rows)
                          (
                            id: row.id,
                            draft: row.draft.copyWith(
                              squadId: value,
                              clearSquad: value == null,
                              unit: unit,
                            ),
                          ),
                      ];
                    }),
                  ),
                  if (_previewReady) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.l10n.bulkPersonnelCountFound(_rows.length),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (unknownRankCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          context.l10n
                              .bulkPersonnelUnknownRankCount(unknownRankCount),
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
                          context.l10n.bulkPersonnelDuplicatesSkipped(
                            duplicateIndexes.length,
                          ),
                          style: TextStyle(color: context.pendingColor),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < _rows.length; i++)
                      BulkPersonnelPreviewCard(
                        key: ValueKey('bulk-personnel-card-${_rows[i].id}'),
                        index: i,
                        rowId: _rows[i].id,
                        squadSyncVersion: _squadSyncVersion,
                        item: _rows[i].draft,
                        squads: squads,
                        matchingPeople:
                            _matchingPeople(_rows[i].draft, existingPersonnel),
                        needsDecision: needsDecision(_rows[i].draft),
                        isDuplicate: duplicateIndexes.contains(i),
                        isExpanded: _expandedRowIds.contains(_rows[i].id),
                        saving: _saving,
                        onExpansionChanged: (expanded) => setState(() {
                          if (expanded) {
                            _expandedRowIds.add(_rows[i].id);
                          } else {
                            _expandedRowIds.remove(_rows[i].id);
                          }
                        }),
                        onRemove: () => setState(() {
                          _expandedRowIds.remove(_rows[i].id);
                          _rows = List.of(_rows)..removeAt(i);
                        }),
                        onChanged: (updated) => _updateItem(i, updated),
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
                onPressed: _rows.isEmpty ||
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
