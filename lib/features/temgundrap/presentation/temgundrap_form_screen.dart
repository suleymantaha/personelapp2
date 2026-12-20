import 'dart:convert';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/widgets/confirm_discard_changes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_description_templates_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_catalog_manager_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operations_section.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_workflow_actions.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_editor_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_import_activities_dialog.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';

class TemgundrapFormScreen extends StatefulWidget {
  const TemgundrapFormScreen({
    super.key,
    this.initialDocument,
    this.initialDate,
    this.repository,
  });
  final TemgundrapDocument? initialDocument;
  final DateTime? initialDate;
  final TemgundrapRepository? repository;
  @override
  State<TemgundrapFormScreen> createState() => _TemgundrapFormScreenState();
}

class _TemgundrapFormScreenState extends State<TemgundrapFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TemgundrapRepository _repository;
  late String _baseline;
  bool _allowExit = false;
  bool _confirming = false;
  late DateTime _date;
  late final TextEditingController _unitTitle;
  late final TextEditingController _approverName;
  late final TextEditingController _approverRank;
  late final TextEditingController _approverDuty;
  late List<TemgundrapOperation> _operations;
  bool _saving = false;
  bool _isDraft = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? TemgundrapRepository();
    final initial = widget.initialDocument;
    _date = initial?.date ?? widget.initialDate ?? DateTime.now();
    _unitTitle = TextEditingController(text: initial?.unitTitle ?? '');
    _approverName = TextEditingController(text: initial?.approverName ?? '');
    _approverRank = TextEditingController(text: initial?.approverRank ?? '');
    _approverDuty = TextEditingController(text: initial?.approverDuty ?? '');
    _operations = [...?initial?.operations];
    _isDraft = initial?.isDraft ?? true;

    _baseline = _snapshot();
    for (final controller in [
      _unitTitle,
      _approverName,
      _approverRank,
      _approverDuty,
    ]) {
      controller.addListener(_changed);
    }
    if (initial == null) {
      _loadDefaults();
    }
  }

  String _snapshot() => jsonEncode({
        'date': _date.toIso8601String(),
        'unit': _unitTitle.text,
        'name': _approverName.text,
        'rank': _approverRank.text,
        'duty': _approverDuty.text,
        'draft': _isDraft,
        'operations':
            _operations.map((operation) => operation.toJson()).toList(),
      });

  bool get _dirty => _snapshot() != _baseline;
  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _leave([bool? saved]) async {
    if (!mounted) return;
    setState(() => _allowExit = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) AppNavigator.popOrDashboard(context, saved);
  }

  Future<void> _back() async {
    if (_saving || _confirming) return;
    _confirming = true;
    try {
      if (!_dirty || await confirmDiscardChanges(context)) await _leave();
    } finally {
      _confirming = false;
    }
  }

  Future<void> _loadDefaults() async {
    try {
      final defaults = await _repository.getApproverDefaults();
      if (!mounted || _dirty) return;
      setState(() {
        _unitTitle.text = defaults.unitTitle;
        _approverName.text = defaults.name;
        _approverRank.text = defaults.rank;
        _approverDuty.text = defaults.duty;
        _baseline = _snapshot();
      });
    } catch (error) {
      if (mounted) {
        AppNotifications.error(
            context.l10n.temgundrapApproverDefaultsLoadFailed('$error'));
      }
    }
  }

  @override
  void dispose() {
    _unitTitle.dispose();
    _approverName.dispose();
    _approverRank.dispose();
    _approverDuty.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _date = value);
  }

  Future<void> _addOperation() async {
    final operation = await showDialog<TemgundrapOperation>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TemgundrapOperationEditorDialog(
        existingOperations: _operations,
        baseDate: _date,
      ),
    );
    if (operation != null) setState(() => _operations.add(operation));
  }

  Future<void> _loadLastDay() async {
    final ops = await TemgundrapFormWorkflowActions.loadLastDayOperations(
      context: context,
      repository: _repository,
      targetDate: _date,
      hasExistingOperations: _operations.isNotEmpty,
      currentDocumentId: widget.initialDocument?.id,
    );
    if (ops != null && mounted) setState(() => _operations = ops);
  }

  Future<void> _pickFromArchive() async {
    final res = await TemgundrapFormWorkflowActions.pickFromArchive(
      context: context,
      repository: _repository,
      targetDate: _date,
      currentDocumentId: widget.initialDocument?.id,
    );
    if (res == null || !mounted) return;
    setState(() {
      if (res.replaceExisting) {
        _operations = res.operations;
      } else {
        _operations.addAll(res.operations);
      }
    });
    AppNotifications.success(
      context.l10n.temgundrapArchiveAddedSuccess(res.operations.length),
    );
  }

  void _duplicateOperation(int index) {
    final copy = TemgundrapScheduleShifter.duplicate(_operations[index]);
    setState(() => _operations.insert(index + 1, copy));
  }

  void _moveOperation(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _operations.length) return;
    setState(() {
      final item = _operations.removeAt(index);
      _operations.insert(target, item);
    });
  }

  Future<void> _openCatalogManager() async {
    final updated = await showTemgundrapCatalogManager(context);
    if (updated != null && mounted) {
      AppNotifications.success(context.l10n.temgundrapCatalogSaved);
    }
  }

  Future<void> _importFromActivities() async {
    final imported = await showDialog<List<TemgundrapOperation>>(
      context: context,
      barrierDismissible: true,
      builder: (_) => TemgundrapImportActivitiesDialog(
        initialDate: _date,
        existingOperations: _operations,
      ),
    );
    if (imported != null && imported.isNotEmpty && mounted) {
      final existingIds = _operations.map((op) => op.id).toSet();
      final toAdd = imported.where((op) {
        return existingIds.add(op.id);
      }).toList();

      if (toAdd.isEmpty) {
        AppNotifications.info(context.l10n.temgundrapAllSelectedAlreadyAdded);
        return;
      }

      setState(() => _operations.addAll(toAdd));
      AppNotifications.success(
        context.l10n.temgundrapImportSuccess(toAdd.length),
      );
    }
  }

  Future<void> _editOperation(int index) async {
    final operation = await showDialog<TemgundrapOperation>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TemgundrapOperationEditorDialog(
        initialOperation: _operations[index],
        existingOperations: _operations,
        excludeOperationIndex: index,
        baseDate: _date,
      ),
    );
    if (operation != null) {
      setState(() => _operations[index] = operation);
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_operations.isEmpty) {
      AppNotifications.warning(
          context.l10n.temgundrapAtLeastOneOperationRequired);
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    try {
      await _repository.save(
        TemgundrapDocument(
          id: widget.initialDocument?.id ??
              now.microsecondsSinceEpoch.toString(),
          date: _date,
          unitTitle: _unitTitle.text.trim(),
          approverName: _approverName.text.trim(),
          approverRank: _approverRank.text.trim(),
          approverDuty: _approverDuty.text.trim(),
          operations: _operations,
          isDraft: _isDraft,
          updatedAt: now,
        ),
      );
      await _leave(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.temgundrapSaveFailed('$error'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
        canPop: _allowExit || (!_saving && !_dirty),
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _back();
        },
        child: Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                key: const Key('open-catalog-manager'),
                tooltip: context.l10n.temgundrapCatalogManagerTitle,
                icon: const Icon(Icons.tune_outlined),
                onPressed: _saving ? null : _openCatalogManager,
              ),
              IconButton(
                tooltip: context.l10n.temgundrapDescriptionTemplatesTitle,
                icon: const Icon(Icons.description_outlined),
                onPressed: _saving
                    ? null
                    : () async {
                        try {
                          await showTemgundrapDescriptionTemplates(context);
                        } catch (_) {
                          if (context.mounted) {
                            AppNotifications.error(
                              context.l10n
                                  .temgundrapDescriptionTemplatesOpenSaveFailed,
                            );
                          }
                        }
                      },
              ),
            ],
            leading: BackButton(onPressed: _saving ? null : _back),
            title: Text(
              widget.initialDocument == null
                  ? context.l10n.temgundrapNewDocument
                  : context.l10n.temgundrapEditDocument,
            ),
          ),
          body: TurkishFlagWatermarkBackground(
            child: AbsorbPointer(
              absorbing: _saving,
              child: Form(
                key: _formKey,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                            child: Column(children: [
                              TextFormField(
                                key: const Key('document-unit-title'),
                                controller: _unitTitle,
                                decoration: InputDecoration(
                                  labelText: context.l10n.temgundrapUnitTitle,
                                  hintText: context.l10n.temgundrapUnitHint,
                                  prefixIcon: const Icon(Icons.account_balance),
                                ),
                                validator: (value) => _required(value, context),
                              ),
                              ListTile(
                                key: const Key('document-date'),
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.calendar_month),
                                title: Text(context.l10n.temgundrapDocumentDate),
                                subtitle: Text(
                                  '${_date.day.toString().padLeft(2, '0')}.${_date.month.toString().padLeft(2, '0')}.${_date.year}',
                                ),
                                trailing: const Icon(Icons.edit_calendar),
                                onTap: _pickDate,
                              ),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TemgundrapOperationsSection(
                          operations: _operations,
                          onImportFromActivities: _importFromActivities,
                          onLoadLastDay: _loadLastDay,
                          onPickFromArchive: _pickFromArchive,
                          onAddOperation: _addOperation,
                          onEditOperation: _editOperation,
                          onDeleteOperation: (i) =>
                              setState(() => _operations.removeAt(i)),
                          onDuplicateOperation: _duplicateOperation,
                          onMoveOperation: _moveOperation,
                        ),
                        const SizedBox(height: 16),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: ExpansionTile(
                            key: const Key('approver-section-tile'),
                            leading: const Icon(Icons.verified_user_outlined),
                            title: Text(
                              context.l10n.temgundrapApprovalInfo,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              _approverName.text.trim().isEmpty
                                  ? context.l10n.temgundrapApproverExpandHint
                                  : '${_approverRank.text.trim()} ${_approverName.text.trim()}'.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                            children: [
                              TextFormField(
                                controller: _approverName,
                                decoration: InputDecoration(
                                  labelText: context.l10n.temgundrapApproverName,
                                  hintText: context.l10n.temgundrapApproverNameHint,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _approverRank,
                                decoration: InputDecoration(
                                  labelText: context.l10n.personnelRank,
                                  hintText: context.l10n.temgundrapApproverRankHint,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _approverDuty,
                                decoration: InputDecoration(
                                  labelText: context.l10n.temgundrapApproverDuty,
                                  hintText: context.l10n.temgundrapApproverDutyHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                          title: Text(context.l10n.temgundrapSaveAsDraft),
                          value: _isDraft,
                          onChanged: (value) => setState(() => _isDraft = value),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          key: const Key('save-document'),
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child:
                                Text(context.l10n.temgundrapSaveDocumentButton),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  String? _required(String? value, BuildContext context) =>
      value == null || value.trim().isEmpty
          ? context.l10n.temgundrapRequiredField
          : null;
}
