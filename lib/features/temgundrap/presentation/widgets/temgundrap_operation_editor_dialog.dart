import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/personnel/data/personnel_repository.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_workflow_actions.dart';
import 'package:personelapp2/features/temgundrap/presentation/view_models/temgundrap_operation_draft.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_commander_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_live_preview_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_area_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_preset_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_strength_editor.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_time_section.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_vehicle_editor.dart';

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
    _draft = TemgundrapOperationDraft(now: widget.baseDate, initial: widget.initialOperation);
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
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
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
    final res = await saveDraftAsTemgundrapPreset(context: context, store: _catalogStore, draft: _draft);
    if (res != null && mounted) {
      setState(() {
        _catalog = res.catalog;
        _selectedPresetId = res.selectedId;
      });
    }
  }

  Future<void> _deleteSelectedPreset() async {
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
  }

  Future<void> _pickDescriptionTemplate() async {
    final picked = await TemgundrapFormWorkflowActions.pickDescriptionTemplate(
      context: context,
      repository: TemgundrapRepository(),
    );
    if (picked == null || !mounted) return;
    _descriptionController.text = picked;
    _draft.description = picked;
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
        final ok = await TemgundrapFormWorkflowActions.confirmConflicts(context: context, conflicts: conflicts);
        if (!ok || !mounted) return;
      }
    }
    if (mounted) Navigator.pop(context, candidate);
  }

  Widget _buildMissionCard(BuildContext context, Set<String> purposeItems) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TemgundrapPresetPicker(
              embedded: true,
              presets: _catalog.allPresets,
              selectedPresetId: _selectedPresetId,
              onSelect: _applyPreset,
              onSaveCurrent: _saveCurrentAsPreset,
              onDeleteSelected: _deleteSelectedPreset,
            ),
            const Divider(height: 20),
            DropdownButtonFormField<String>(
              key: const Key('issuing-unit'),
              initialValue: _draft.issuingUnit,
              isExpanded: true,
              decoration: InputDecoration(isDense: true, labelText: context.l10n.temgundrapIssuingUnit),
              items: {defaultTemgundrapIssuingUnit, if (_draft.issuingUnit.trim().isNotEmpty) _draft.issuingUnit}
                  .map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (v) => _draft.issuingUnit = v ?? '',
            ),
            const SizedBox(height: 10),
            TemgundrapOperationAreaPicker(initialValue: _draft.operationArea, areas: _catalog.areaOptionsWithCustom, onChanged: (v) => _draft.operationArea = v),
            const SizedBox(height: 10),
            KeyedSubtree(
              key: ValueKey('purpose-wrap-${_draft.purpose}'),
              child: DropdownButtonFormField<String>(
                key: const Key('operation-purpose'),
                initialValue: _draft.purpose,
                isExpanded: true,
                decoration: InputDecoration(isDense: true, labelText: context.l10n.temgundrapOperationPurpose),
                selectedItemBuilder: (_) => purposeItems
                    .map((e) => Align(alignment: Alignment.centerLeft, child: Text(e.replaceAll('\n', ' '), maxLines: 1, overflow: TextOverflow.ellipsis)))
                    .toList(),
                items: purposeItems.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                onChanged: (v) => _draft.purpose = v ?? '',
              ),
            ),
          ],
        ),
      );

  Widget _buildForceCard(BuildContext context, AsyncValue<List<dynamic>> personnel) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            personnel.when(
              data: (items) => TemgundrapCommanderPicker(
                key: ValueKey('commander-${_draft.commander?.name ?? ""}'),
                embedded: true,
                initialValue: _draft.commander,
                options: items
                    .map((item) => TemgundrapCommanderOption(id: item.id as int, name: item.adSoyad as String, rank: item.rutbe as String, phone: (item.telefon as String?) ?? ''))
                    .toList(),
                onChanged: _draft.setCommander,
                onPhoneLearned: (personnelId, phone) async {
                  await PersonnelRepository(ref.read(databaseProvider)).updatePersonnelPhone(personnelId, phone);
                  ref.invalidate(allPersonnelProvider);
                },
              ),
              loading: () => const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(context.l10n.temgundrapPersonnelListLoadError(error.toString())),
            ),
            const Divider(height: 24),
            TemgundrapStrengthEditor(embedded: true, value: _draft.strength, onChanged: _draft.setStrength),
            const Divider(height: 24),
            TemgundrapVehicleEditor(
              embedded: true,
              catalog: _catalog.vehicles,
              vehicles: _draft.vehicles,
              onAdd: (v) { if (!_draft.addVehicle(v)) AppNotifications.info(context.l10n.temgundrapVehiclePlateAlreadyExists); },
              onRemove: _draft.removeVehicle,
            ),
          ],
        ),
      );

  Widget _buildScheduleAndNotesCard(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TemgundrapTimeSection(
              embedded: true,
              startAt: _draft.startAt,
              endAt: _draft.endAt,
              onStartTap: () async { final v = await _pickDateTime(_draft.startAt); if (v != null) _draft.setStart(v); },
              onEndTap: () async { final v = await _pickDateTime(_draft.endAt); if (v != null) _draft.setEnd(v); },
              onEndPlusOneDay: () => _draft.setEnd(_draft.endAt.add(const Duration(days: 1))),
              onStartTimeChanged: _draft.setStart,
              onEndTimeChanged: _draft.setEnd,
            ),
            const Divider(height: 24),
            TextFormField(
              key: const Key('operation-description'),
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(isDense: true, labelText: context.l10n.temgundrapDescription),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('pick-description-template'),
                onPressed: _pickDescriptionTemplate,
                icon: const Icon(Icons.description_outlined, size: 18),
                label: Text(context.l10n.temgundrapUseDescriptionTemplate),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final personnel = ref.watch(allPersonnelProvider);
    final purposeItems = {..._catalog.purposes, if (_draft.purpose.trim().isNotEmpty) _draft.purpose};
    final preview = TemgundrapLivePreviewCard(
      operationArea: _draft.operationArea,
      purpose: _draft.purpose,
      startAt: _draft.startAt,
      endAt: _draft.endAt,
      strength: _draft.strength,
      vehicles: _draft.vehicles,
    );
    final submitButton = FilledButton.icon(
      onPressed: _submit,
      icon: const Icon(Icons.check_rounded),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(widget.initialOperation == null ? context.l10n.temgundrapAddOperationAction : context.l10n.temgundrapUpdateOperationAction),
      ),
    );
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.initialOperation == null ? context.l10n.temgundrapAddOperationTitle : context.l10n.temgundrapEditOperationTitle),
          leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
          actions: [
            TextButton.icon(
              key: const Key('operation-save'),
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: Text((widget.initialOperation == null ? context.l10n.commonAdd : context.l10n.commonUpdate).toUpperCase()),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.isMobile ? AppSpacing.compactPagePadding : AppSpacing.widePagePadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 880) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Column(children: [_buildMissionCard(context, purposeItems), _buildScheduleAndNotesCard(context)])),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_buildForceCard(context, personnel), preview, const SizedBox(height: AppSpacing.md), submitButton])),
                        ],
                      );
                    }
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_buildMissionCard(context, purposeItems), _buildForceCard(context, personnel), _buildScheduleAndNotesCard(context), preview, const SizedBox(height: AppSpacing.md), submitButton]);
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
