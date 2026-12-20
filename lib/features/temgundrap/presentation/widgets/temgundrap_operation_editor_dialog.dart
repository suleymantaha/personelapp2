import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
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
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_area_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_live_preview_card.dart';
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
        lastDate: DateTime(2100));
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(initial));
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
        final ok = await TemgundrapFormWorkflowActions.confirmConflicts(
            context: context, conflicts: conflicts);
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
    return Dialog.fullscreen(
        child: Scaffold(
      appBar: AppBar(
        title: Text(widget.initialOperation == null
            ? context.l10n.temgundrapAddOperationTitle
            : context.l10n.temgundrapEditOperationTitle),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close)),
        actions: [
          TextButton.icon(
              key: const Key('operation-save'),
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: Text((widget.initialOperation == null
                      ? context.l10n.commonAdd
                      : context.l10n.commonUpdate)
                  .toUpperCase()))
        ],
      ),
      body: Form(
          key: _formKey,
          child: Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              TemgundrapPresetPicker(
                presets: _catalog.allPresets,
                selectedPresetId: _selectedPresetId,
                onSelect: _applyPreset,
                onSaveCurrent: _saveCurrentAsPreset,
                onDeleteSelected: _deleteSelectedPreset,
              ),
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        DropdownButtonFormField<String>(
                          key: const Key('issuing-unit'),
                          initialValue: _draft.issuingUnit,
                          isExpanded: true,
                          decoration: InputDecoration(
                              labelText: context.l10n.temgundrapIssuingUnit),
                          items: {defaultTemgundrapIssuingUnit, if (_draft.issuingUnit.trim().isNotEmpty) _draft.issuingUnit}
                              .map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
                          onChanged: (value) => _draft.issuingUnit = value ?? '',
                        ),
                        const SizedBox(height: 12),
                        TemgundrapOperationAreaPicker(
                          initialValue: _draft.operationArea,
                          areas: _catalog.areaOptionsWithCustom,
                          onChanged: (value) => _draft.operationArea = value,
                        ),
                        const SizedBox(height: 12),
                        KeyedSubtree(
                          key: ValueKey('purpose-wrap-${_draft.purpose}'),
                          child: DropdownButtonFormField<String>(
                            key: const Key('operation-purpose'),
                            initialValue: _draft.purpose,
                            isExpanded: true,
                            decoration: InputDecoration(
                                labelText:
                                    context.l10n.temgundrapOperationPurpose),
                            selectedItemBuilder: (_) => purposeItems
                                .map((e) => Align(alignment: Alignment.centerLeft, child: Text(e.replaceAll('\n', ' '), maxLines: 1, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            items: purposeItems
                                .map((item) => DropdownMenuItem(
                                    value: item, child: Text(item)))
                                .toList(),
                            onChanged: (value) => _draft.purpose = value ?? '',
                          ),
                        ),
                      ]))),
              personnel.when(
                data: (items) => TemgundrapCommanderPicker(
                  key: ValueKey('commander-${_draft.commander?.name ?? ""}'),
                  initialValue: _draft.commander,
                  options: items
                      .map((item) => TemgundrapCommanderOption(
                          id: item.id,
                          name: item.adSoyad,
                          rank: item.rutbe,
                          phone: item.telefon ?? ''))
                      .toList(),
                  onChanged: _draft.setCommander,
                  onPhoneLearned: (personnelId, phone) async {
                    await PersonnelRepository(ref.read(databaseProvider))
                        .updatePersonnelPhone(personnelId, phone);
                    ref.invalidate(allPersonnelProvider);
                  },
                ),
                loading: () => const Card(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()))),
                error: (error, _) => Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(context.l10n.temgundrapPersonnelListLoadError(
                          error.toString(),
                        )))),
              ),
              TemgundrapStrengthEditor(
                  value: _draft.strength, onChanged: _draft.setStrength),
              TemgundrapVehicleEditor(
                catalog: _catalog.vehicles,
                vehicles: _draft.vehicles,
                onAdd: (vehicle) {
                  if (!_draft.addVehicle(vehicle)) {
                    AppNotifications.info(
                      context.l10n.temgundrapVehiclePlateAlreadyExists,
                    );
                  }
                },
                onRemove: _draft.removeVehicle,
              ),
              TemgundrapTimeSection(
                startAt: _draft.startAt,
                endAt: _draft.endAt,
                onStartTap: () async { final v = await _pickDateTime(_draft.startAt); if (v != null) _draft.setStart(v); },
                onEndTap: () async { final v = await _pickDateTime(_draft.endAt); if (v != null) _draft.setEnd(v); },
                onEndPlusOneDay: () => _draft.setEnd(_draft.endAt.add(const Duration(days: 1))),
                onStartTimeChanged: _draft.setStart,
                onEndTimeChanged: _draft.setEnd,
              ),
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                              key: const Key('operation-description'),
                              controller: _descriptionController,
                              maxLines: 4,
                              decoration: InputDecoration(
                                  labelText: context.l10n.temgundrapDescription)),
                          Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                  key: const Key('pick-description-template'),
                                  onPressed: _pickDescriptionTemplate,
                                  icon: const Icon(Icons.description_outlined, size: 18),
                                  label: Text(context.l10n.temgundrapUseDescriptionTemplate))),
                        ],
                      ))),
              const SizedBox(height: 12),
              TemgundrapLivePreviewCard(
                operationArea: _draft.operationArea, purpose: _draft.purpose,
                startAt: _draft.startAt, endAt: _draft.endAt,
                strength: _draft.strength, vehicles: _draft.vehicles,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check),
                  label: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(widget.initialOperation == null
                          ? context.l10n.temgundrapAddOperationAction
                          : context.l10n.temgundrapUpdateOperationAction))),
            ]),
          ))),
    ));
  }
}
