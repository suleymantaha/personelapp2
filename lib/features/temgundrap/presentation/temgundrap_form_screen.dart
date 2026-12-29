import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/confirm_discard_changes.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_dialogs.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_workflow_actions.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_form_header_cards.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operations_section.dart';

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
    for (final c in [_unitTitle, _approverName, _approverRank, _approverDuty]) {
      c.addListener(_changed);
    }
    if (initial == null) _loadDefaults();
  }

  String _snapshot() => TemgundrapFormDialogs.snapshotJson(
        date: _date,
        unitTitle: _unitTitle.text,
        approverName: _approverName.text,
        approverRank: _approverRank.text,
        approverDuty: _approverDuty.text,
        isDraft: _isDraft,
        operations: _operations,
      );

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
    final defaults =
        await TemgundrapFormDialogs.loadApproverDefaults(context, _repository);
    if (defaults == null || !mounted || _dirty) return;
    setState(() {
      _unitTitle.text = defaults.unitTitle;
      _approverName.text = defaults.name;
      _approverRank.text = defaults.rank;
      _approverDuty.text = defaults.duty;
      _baseline = _snapshot();
    });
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
    final value = await TemgundrapFormDialogs.pickDocumentDate(context, _date);
    if (value != null) setState(() => _date = value);
  }

  Future<void> _addOperation() async {
    final operation = await TemgundrapFormDialogs.openOperationEditor(
      context,
      existingOperations: _operations,
      baseDate: _date,
    );
    if (operation != null) setState(() => _operations.add(operation));
  }

  Future<void> _editOperation(int index) async {
    final operation = await TemgundrapFormDialogs.openOperationEditor(
      context,
      initialOperation: _operations[index],
      existingOperations: _operations,
      excludeOperationIndex: index,
      baseDate: _date,
    );
    if (operation != null) setState(() => _operations[index] = operation);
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

  Future<void> _importFromActivities() async {
    final toAdd = await TemgundrapFormDialogs.importFromActivities(
      context,
      initialDate: _date,
      existingOperations: _operations,
    );
    if (toAdd.isNotEmpty && mounted) setState(() => _operations.addAll(toAdd));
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

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_operations.isEmpty) {
      AppNotifications.warning(
        context.l10n.temgundrapAtLeastOneOperationRequired,
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    try {
      final saved = await TemgundrapFormDialogs.saveDocument(
        context,
        repository: _repository,
        document: TemgundrapDocument(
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
      if (saved) await _leave(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope<bool>(
      canPop: _allowExit || (!_saving && !_dirty),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              key: const Key('open-catalog-manager'),
              tooltip: l10n.temgundrapCatalogManagerTitle,
              icon: const Icon(Icons.tune_outlined),
              onPressed: _saving
                  ? null
                  : () => TemgundrapFormDialogs.openCatalogManager(context),
            ),
            IconButton(
              tooltip: l10n.temgundrapDescriptionTemplatesTitle,
              icon: const Icon(Icons.description_outlined),
              onPressed: _saving
                  ? null
                  : () => TemgundrapFormDialogs.openDescriptionTemplates(context),
            ),
          ],
          leading: BackButton(onPressed: _saving ? null : _back),
          title: Text(widget.initialDocument == null
              ? l10n.temgundrapNewDocument
              : l10n.temgundrapEditDocument),
        ),
        body: AbsorbPointer(
          absorbing: _saving,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.isMobile
                    ? AppSpacing.compactPagePadding
                    : AppSpacing.widePagePadding,
                vertical: AppSpacing.md,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.readableContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TemgundrapFormHeaderCard(
                        unitTitleController: _unitTitle,
                        date: _date,
                        onPickDate: _pickDate,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? l10n.temgundrapRequiredField
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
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
                      const SizedBox(height: AppSpacing.sm),
                      TemgundrapApproverSettingsCard(
                        nameController: _approverName,
                        rankController: _approverRank,
                        dutyController: _approverDuty,
                        isDraft: _isDraft,
                        onDraftChanged: (v) => setState(() => _isDraft = v),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton.icon(
                        key: const Key('save-document'),
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Text(l10n.temgundrapSaveDocumentButton),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
