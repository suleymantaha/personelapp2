import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_models.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_service.dart';
import 'package:personelapp2/features/personnel/presentation/widgets/bulk_phone_match_row_card.dart';
import 'package:personelapp2/features/personnel/services/bulk_phone_source_loader.dart';

Future<BulkPhoneApplyResult?> showBulkPhoneAssignDialog(
  BuildContext context, {
  BulkPhoneSourceLoader sourceLoader = const DeviceBulkPhoneSourceLoader(),
}) {
  return showDialog<BulkPhoneApplyResult>(
    context: context,
    builder: (_) => BulkPhoneAssignDialog(sourceLoader: sourceLoader),
  );
}

class BulkPhoneAssignDialog extends ConsumerStatefulWidget {
  const BulkPhoneAssignDialog({
    this.sourceLoader = const DeviceBulkPhoneSourceLoader(),
    super.key,
  });

  final BulkPhoneSourceLoader sourceLoader;

  @override
  ConsumerState<BulkPhoneAssignDialog> createState() =>
      _BulkPhoneAssignDialogState();
}

class _BulkPhoneAssignDialogState extends ConsumerState<BulkPhoneAssignDialog> {
  final _textController = TextEditingController();
  List<BulkPhoneMatchRow> _rows = const [];
  List<PersonelTableData> _personnelSnapshot = const [];
  bool _previewReady = false;
  bool _overwriteExisting = false;
  bool _hideUnmatched = false;
  bool _loading = false;
  bool _saving = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showMatchedRows(
    List<BulkPhoneSourceEntry> entries, {
    bool filterUnmatched = false,
    String? emptyMessage,
  }) {
    final personnel = ref.read(allPersonnelProvider).valueOrNull ?? const [];
    final matched = BulkPhoneAssignService.matchEntries(
      entries,
      personnel,
      overwriteExisting: _overwriteExisting,
    );
    final effective = filterUnmatched
        ? matched
            .where((r) =>
                r.status != BulkPhoneRowStatus.unmatched &&
                r.status != BulkPhoneRowStatus.invalidPhone)
            .toList(growable: false)
        : matched;
    if (effective.isEmpty) {
      AppNotifications.warning(
        emptyMessage ?? context.l10n.personnelBulkPhoneNoValidEntries,
      );
      return;
    }
    setState(() {
      _personnelSnapshot = personnel;
      _rows = effective;
      _previewReady = true;
    });
  }

  void _parsePastedText() {
    final entries = BulkPhoneAssignService.parseText(_textController.text);
    _showMatchedRows(entries);
  }

  Future<void> _loadFromFile() async {
    setState(() => _loading = true);
    try {
      final entries = await widget.sourceLoader.pickFromFile();
      if (!mounted || entries == null) return;
      _showMatchedRows(entries);
    } catch (error) {
      if (mounted) {
        AppNotifications.error(
          context.l10n.personnelBulkPhoneFileError('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadFromContacts() async {
    setState(() => _loading = true);
    try {
      final entries = await widget.sourceLoader.loadFromContacts();
      if (!mounted) return;
      if (entries == null) {
        AppNotifications.warning(context.l10n.personnelBulkPhoneContactsDenied);
        return;
      }
      _showMatchedRows(
        entries,
        filterUnmatched: true,
        emptyMessage: context.l10n.personnelBulkPhoneNoMatchesInContacts,
      );
    } catch (error) {
      if (mounted) {
        AppNotifications.error(
          context.l10n.personnelBulkPhoneFileError('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setOverwriteExisting(bool value) {
    setState(() {
      _overwriteExisting = value;
      _rows = [
        for (final row in _rows)
          if (row.status == BulkPhoneRowStatus.conflict)
            row.copyWith(selected: value)
          else
            row,
      ];
    });
  }

  void _updateRow(int index, BulkPhoneMatchRow updated) {
    setState(() {
      _rows = List.of(_rows)..[index] = updated;
    });
  }

  void _selectManualPersonnel(int index, PersonelTableData? target) {
    final row = _rows[index];
    if (target == null) {
      _updateRow(index, row.copyWith(clearMatched: true, selected: false));
      return;
    }
    final status = BulkPhoneAssignService.classifyMatch(
      target,
      row.formattedPhone,
    );
    final selected = status == BulkPhoneRowStatus.matched ||
        (status == BulkPhoneRowStatus.conflict && _overwriteExisting);
    _updateRow(
      index,
      row.copyWith(
        matchedPersonnel: target,
        status: status,
        selected: selected,
      ),
    );
  }

  Future<void> _apply() async {
    if (_saving) return;
    final updates = BulkPhoneAssignService.buildUpdatesMap(_rows);
    if (updates.isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(personnelRepositoryProvider);
      final updatedCount = await repo.updatePersonnelPhonesBatch(updates);
      final skipped = _rows.length - updatedCount;
      if (mounted) {
        Navigator.of(context).pop(
          BulkPhoneApplyResult(
            updatedCount: updatedCount,
            skippedCount: skipped < 0 ? 0 : skipped,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        AppNotifications.error(
          context.l10n.personnelErrorSaveFailed('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.watch(allPersonnelProvider);
    final busy = _loading || _saving;
    final applyCount = BulkPhoneAssignService.buildUpdatesMap(_rows).length;
    final readyCount = _rows.where((r) => r.status == BulkPhoneRowStatus.matched).length;
    final conflictCount = _rows.where((r) => r.status == BulkPhoneRowStatus.conflict).length;
    final sameCount = _rows.where((r) => r.status == BulkPhoneRowStatus.alreadySame).length;
    final unmatchedCount = _rows.where((r) =>
        r.status == BulkPhoneRowStatus.unmatched ||
        r.status == BulkPhoneRowStatus.ambiguous ||
        r.status == BulkPhoneRowStatus.invalidPhone).length;
    final visibleIndices = [
      for (var i = 0; i < _rows.length; i++)
        if (!_hideUnmatched ||
            (_rows[i].status != BulkPhoneRowStatus.unmatched &&
                _rows[i].status != BulkPhoneRowStatus.invalidPhone))
          i,
    ];

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        title: Text(l10n.personnelBulkPhoneDialogTitle),
        content: SizedBox(
          width: 560,
          height: _previewReady ? 460 : 320,
          child: _previewReady
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.personnelBulkPhoneSummary(readyCount, conflictCount, sameCount, unmatchedCount),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textSecondary),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.personnelBulkPhoneOverwriteLabel),
                      value: _overwriteExisting,
                      onChanged: busy ? null : _setOverwriteExisting,
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.personnelBulkPhoneOnlyUnmatchedToggle),
                      value: _hideUnmatched,
                      onChanged: busy ? null : (v) => setState(() => _hideUnmatched = v),
                    ),
                    const Divider(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: visibleIndices.length,
                        itemBuilder: (context, pos) {
                          final idx = visibleIndices[pos];
                          return BulkPhoneMatchRowCard(
                            row: _rows[idx],
                            allPersonnel: _personnelSnapshot,
                            onToggleSelected: (checked) => _updateRow(idx, _rows[idx].copyWith(selected: checked)),
                            onSelectPersonnel: (target) => _selectManualPersonnel(idx, target),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        OutlinedButton.icon(
                          key: const Key('bulk-phone-pick-file'),
                          onPressed: busy ? null : _loadFromFile,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(l10n.personnelBulkPhonePickFileAction),
                        ),
                        OutlinedButton.icon(
                          key: const Key('bulk-phone-from-contacts'),
                          onPressed: busy || kIsWeb ? null : _loadFromContacts,
                          icon: const Icon(Icons.contacts_outlined),
                          label: Text(l10n.personnelBulkPhoneContactsAction),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        key: const Key('bulk-phone-text-input'),
                        controller: _textController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          labelText: l10n.personnelBulkPhoneInputLabel,
                          hintText: l10n.personnelBulkPhoneTextHint,
                          alignLabelWithHint: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          if (_previewReady)
            TextButton(
              onPressed: busy
                  ? null
                  : () => setState(() => _previewReady = false),
              child: Text(l10n.personnelBulkPhoneBackToInput),
            ),
          TextButton(
            onPressed: busy ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          if (!_previewReady)
            ElevatedButton(
              key: const Key('bulk-phone-preview-button'),
              onPressed: busy ? null : _parsePastedText,
              child: Text(l10n.personnelBulkPhonePreviewAction),
            )
          else
            ElevatedButton(
              key: const Key('bulk-phone-apply-button'),
              onPressed: busy || applyCount == 0 ? null : _apply,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.accentOrOlive,
                foregroundColor: context.onAccentOrOlive,
              ),
              child: Text(l10n.personnelBulkPhoneApplyButton(applyCount)),
            ),
        ],
      ),
    );
  }
}
