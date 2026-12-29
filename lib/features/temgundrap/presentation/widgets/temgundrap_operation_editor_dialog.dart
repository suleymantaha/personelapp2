import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_workflow_actions.dart';
import 'package:personelapp2/features/temgundrap/presentation/view_models/temgundrap_operation_draft.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_live_preview_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_editor_cards.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_preset_picker.dart';

class TemgundrapOperationEditorDialog extends ConsumerStatefulWidget {
  const TemgundrapOperationEditorDialog({
    super.key,
    this.initialOperation,
    this.existingOperations = const [],
    this.excludeOperationIndex,
    this.baseDate,
    this.catalogStore,
  });

  final TemgundrapOperation? initialOperation;
  final List<TemgundrapOperation> existingOperations;
  final int? excludeOperationIndex;
  final DateTime? baseDate;
  final TemgundrapCatalogStore? catalogStore;

  @override
  ConsumerState<TemgundrapOperationEditorDialog> createState() =>
      _TemgundrapOperationEditorDialogState();
}

class _TemgundrapOperationEditorDialogState
    extends ConsumerState<TemgundrapOperationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TemgundrapOperationDraft _draft;
  late final TemgundrapCatalogStore _catalogStore;
  final _descriptionController = TextEditingController();
  TemgundrapCatalogData _catalog = TemgundrapCatalogData.defaults();
  String? _selectedPresetId;

  DateTime get _baseDate =>
      widget.baseDate ?? widget.initialOperation?.startAt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _catalogStore = widget.catalogStore ?? TemgundrapCatalogStore();
    _draft = TemgundrapOperationDraft(
      now: widget.baseDate,
      initial: widget.initialOperation,
    );
    _descriptionController.text = _draft.description;
    _draft.addListener(_refresh);
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final loaded = await _catalogStore.load();
    if (mounted) setState(() => _catalog = loaded);
  }

  @override
  void dispose() {
    _draft.removeListener(_refresh);
    _draft.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _applyPreset(TemgundrapMissionPreset preset) {
    _draft.applyPreset(preset, _baseDate);
    _descriptionController.text = _draft.description;
    setState(() => _selectedPresetId = preset.id);
  }

  Future<void> _saveCurrentAsPreset() async {
    _draft.description = _descriptionController.text;
    try {
      final res = await saveDraftAsTemgundrapPreset(
        context: context,
        store: _catalogStore,
        draft: _draft,
      );
      if (res != null && mounted) {
        setState(() {
          _catalog = res.catalog;
          _selectedPresetId = res.selectedId;
        });
      }
    } catch (error) {
      if (mounted) {
        AppNotifications.error(context.l10n.temgundrapSaveFailed('$error'));
      }
    }
  }

  Future<void> _deleteSelectedPreset() async {
    try {
      final updated = await deleteTemgundrapPresetIfCustom(
        context: context,
        store: _catalogStore,
        catalog: _catalog,
        selectedPresetId: _selectedPresetId,
      );
      if (updated != null && mounted) {
        setState(() {
          _catalog = updated;
          _selectedPresetId = null;
        });
      }
    } catch (error) {
      if (mounted) {
        AppNotifications.error(context.l10n.temgundrapDeleteFailed('$error'));
      }
    }
  }

  Future<void> _pickDescriptionTemplate() async {
    try {
      final picked = await TemgundrapFormWorkflowActions.pickDescriptionTemplate(
        context: context,
        repository: TemgundrapRepository(),
      );
      if (picked == null || !mounted) return;
      _descriptionController.text = picked;
      _draft.description = picked;
    } catch (error) {
      if (mounted) {
        AppNotifications.error(context.l10n.temgundrapFailedToLoad('$error'));
      }
    }
  }

  Future<void> _onPhoneLearned(int personnelId, String phone) async {
    try {
      await PersonnelRepository(ref.read(databaseProvider))
          .updatePersonnelPhone(personnelId, phone);
      ref.invalidate(allPersonnelProvider);
    } catch (error) {
      if (mounted) {
        AppNotifications.error(context.l10n.temgundrapUpdateFailed('$error'));
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _draft.description = _descriptionController.text;
    final error = _draft.validate(context.l10n);
    if (error != null) {
      AppNotifications.warning(error);
      return;
    }
    final candidate = _draft.buildOperation(id: widget.initialOperation?.id);
    if (widget.existingOperations.isNotEmpty) {
      final conflicts = TemgundrapConflictChecker.check(
        candidate: candidate,
        existing: widget.existingOperations,
        excludeId: widget.initialOperation?.id,
        excludeIndex: widget.excludeOperationIndex,
      );
      if (conflicts.isNotEmpty && mounted) {
        final ok = await TemgundrapFormWorkflowActions.confirmConflicts(
          context: context,
          conflicts: conflicts,
        );
        if (!ok || !mounted) return;
      }
    }
    if (mounted) Navigator.pop(context, candidate);
  }

  @override
  Widget build(BuildContext context) {
    final personnel = ref.watch(allPersonnelProvider);
    final purposeItems = {
      ..._catalog.purposes,
      if (_draft.purpose.trim().isNotEmpty) _draft.purpose,
    };
    final missionCard = TemgundrapEditorMissionCard(
      draft: _draft,
      catalog: _catalog,
      purposeItems: purposeItems,
      selectedPresetId: _selectedPresetId,
      onSelectPreset: _applyPreset,
      onSavePreset: _saveCurrentAsPreset,
      onDeletePreset: _deleteSelectedPreset,
    );
    final forceCard = TemgundrapEditorForceCard(
      draft: _draft,
      catalog: _catalog,
      personnel: personnel,
      onPhoneLearned: _onPhoneLearned,
    );
    final scheduleCard = TemgundrapEditorScheduleCard(
      draft: _draft,
      descriptionController: _descriptionController,
      onStartTap: () async {
        final v = await _pickDateTime(_draft.startAt);
        if (v != null) _draft.setStart(v);
      },
      onEndTap: () async {
        final v = await _pickDateTime(_draft.endAt);
        if (v != null) _draft.setEnd(v);
      },
      onPickDescriptionTemplate: _pickDescriptionTemplate,
    );
    final preview = TemgundrapLivePreviewCard(
      operationArea: _draft.operationArea,
      purpose: _draft.purpose,
      startAt: _draft.startAt,
      endAt: _draft.endAt,
      strength: _draft.strength,
      vehicles: _draft.vehicles,
    );
    final isNew = widget.initialOperation == null;
    final submitButton = FilledButton.icon(
      onPressed: _submit,
      icon: const Icon(Icons.check_rounded),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          isNew
              ? context.l10n.temgundrapAddOperationAction
              : context.l10n.temgundrapUpdateOperationAction,
        ),
      ),
    );

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNew
                ? context.l10n.temgundrapAddOperationTitle
                : context.l10n.temgundrapEditOperationTitle,
          ),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          actions: [
            TextButton.icon(
              key: const Key('operation-save'),
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: Text(
                TurkishStringNormalizer.toUpperTr(
                  isNew ? context.l10n.commonAdd : context.l10n.commonUpdate,
                ),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              context.isMobile
                  ? AppSpacing.compactPagePadding
                  : AppSpacing.widePagePadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 880) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Column(children: [missionCard, scheduleCard])),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [forceCard, preview, const SizedBox(height: AppSpacing.md), submitButton],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        missionCard,
                        forceCard,
                        scheduleCard,
                        preview,
                        const SizedBox(height: AppSpacing.md),
                        submitButton,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
