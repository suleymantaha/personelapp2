import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_batch_toolbar.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_add_submit.dart';

class MatrixDayAddDialog extends ConsumerStatefulWidget {
  const MatrixDayAddDialog({
    super.key,
    required this.person,
    required this.date,
    required this.session,
    this.initialDuty,
    this.initialNote,
    this.moveFromAssignmentId,
    this.sourceActivityName,
    this.forceNewCard = false,
  });

  final PersonelTableData person;
  final DateTime date;
  final UserSessionState session;
  final String? initialDuty;
  final String? initialNote;
  final int? moveFromAssignmentId;
  final String? sourceActivityName;
  final bool forceNewCard;

  static Future<bool> show(
    BuildContext context, {
    required PersonelTableData person,
    required DateTime date,
    required UserSessionState session,
    String? initialDuty,
    String? initialNote,
    int? moveFromAssignmentId,
    String? sourceActivityName,
    bool forceNewCard = false,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => MatrixDayAddDialog(
        person: person,
        date: date,
        session: session,
        initialDuty: initialDuty,
        initialNote: initialNote,
        moveFromAssignmentId: moveFromAssignmentId,
        sourceActivityName: sourceActivityName,
        forceNewCard: forceNewCard,
      ),
    );
    return saved == true;
  }

  @override
  ConsumerState<MatrixDayAddDialog> createState() => _MatrixDayAddDialogState();
}

class _MatrixDayAddDialogState extends ConsumerState<MatrixDayAddDialog> {
  final _nameController = TextEditingController();
  late final TextEditingController _noteController =
      TextEditingController(text: widget.initialNote ?? '');
  List<GunlukFaaliyetTableData> _existingActivities = const [];
  bool _loadingActivities = true;
  bool _loadError = false;
  bool _useExistingCard = false;
  int? _selectedActivityId;
  String? _selectedDuty;
  bool _saving = false;
  String? _nameError;
  String? _cardError;
  String? _dutyError;

  String get _dateStr => DateFormat('yyyy-MM-dd').format(widget.date);
  List<String> get _availableDuties =>
      DutyOrLeaveType.dutiesForRole(isAdmin: widget.session.isAdmin);

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDuty;
    if (initial != null && _availableDuties.contains(initial)) {
      _selectedDuty = initial;
    }
    _loadExistingActivities();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingActivities() async {
    setState(() {
      _loadingActivities = true;
      _loadError = false;
    });
    try {
      final list = await ref
          .read(activityRepositoryProvider)
          .getActivitiesByDate(_dateStr);
      if (!mounted) return;
      setState(() {
        _existingActivities = list;
        _useExistingCard = !widget.forceNewCard && list.isNotEmpty;
        _selectedActivityId = null;
        _loadingActivities = false;
      });
    } catch (error) {
      debugPrint('MatrixDayAddDialog load activities failed: $error');
      if (!mounted) return;
      setState(() {
        _existingActivities = const [];
        _useExistingCard = false;
        _selectedActivityId = null;
        _loadingActivities = false;
        _loadError = true;
      });
    }
  }

  bool get _canSubmit {
    if (_loadingActivities || _saving || _selectedDuty == null) return false;
    if (_useExistingCard) return _selectedActivityId != null;
    return _nameController.text.trim().isNotEmpty;
  }

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final cardName = _nameController.text.trim();
    if (!_useExistingCard && cardName.isEmpty) {
      setState(() => _nameError = l10n.matrixDayEnterCardNameError);
      return;
    }
    if (_useExistingCard && _selectedActivityId == null) {
      setState(() => _cardError = l10n.matrixDaySelectCardError);
      return;
    }
    final duty = _selectedDuty;
    if (duty == null) {
      setState(() => _dutyError = l10n.matrixDaySelectDutyOrStatusError);
      return;
    }

    final noteText = _noteController.text.trim();
    setState(() => _saving = true);
    try {
      final saved = await submitMatrixDayAdd(
        context: context,
        ref: ref,
        person: widget.person,
        dateStr: _dateStr,
        session: widget.session,
        useExistingCard: _useExistingCard,
        selectedActivityId: _selectedActivityId,
        cardName: cardName,
        duty: duty,
        note: noteText.isEmpty ? null : noteText,
        moveFromAssignmentId: widget.moveFromAssignmentId,
        sourceActivityName: widget.sourceActivityName,
      );
      if (saved && mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formattedDate = DateFormat('dd.MM.yyyy').format(widget.date);
    final quickNames = MatrixBatchToolbar.quickCardNamesFor(l10n);
    return AlertDialog(
      title: Text('${widget.person.adSoyad} • $formattedDate'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_loadingActivities)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                if (_loadError)
                  Padding(
                    key: const ValueKey('matrix-add-load-error'),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.commonError,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                      ),
                      TextButton(
                        onPressed: _saving ? null : _loadExistingActivities,
                        child: Text(l10n.commonTryAgain),
                      ),
                    ]),
                  ),
                if (_existingActivities.isNotEmpty) ...[
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Text(l10n.matrixDayExistingCardSegment),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.matrixDayNewCardSegment),
                      ),
                    ],
                    selected: {_useExistingCard},
                    onSelectionChanged: _saving
                        ? null
                        : (s) => setState(() => _useExistingCard = s.first),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_useExistingCard)
                  DropdownButtonFormField<int>(
                    initialValue: _selectedActivityId,
                    isExpanded: true,
                    hint: Text(l10n.matrixDaySelectActivityCardHint),
                    decoration: InputDecoration(
                      labelText: l10n.matrixDayDailyActivityCardLabel,
                      errorText: _cardError,
                      border: const OutlineInputBorder(),
                    ),
                    items: _existingActivities
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.id,
                            child: Text(a.faaliyetAdi,
                                overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (v) => setState(() {
                              _selectedActivityId = v;
                              _cardError = null;
                            }),
                  )
                else ...[
                  TextField(
                    controller: _nameController,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: l10n.matrixDayActivityCardNameLabel,
                      errorText: _nameError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() => _nameError = null),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: quickNames
                        .map(
                          (n) => ActionChip(
                            label: Text(n, style: const TextStyle(fontSize: 11)),
                            onPressed: _saving
                                ? null
                                : () {
                                    _nameController.text = n;
                                    setState(() => _nameError = null);
                                  },
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDuty,
                  isExpanded: true,
                  hint: Text(l10n.matrixDaySelectDutyStatusHint),
                  decoration: InputDecoration(
                    labelText: l10n.matrixDayDutyStatusLabel,
                    errorText: _dutyError,
                    border: const OutlineInputBorder(),
                  ),
                  items: _availableDuties
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (v) => setState(() {
                            _selectedDuty = v;
                            _dutyError = null;
                          }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteController,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: l10n.matrixDayOptionalNoteLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }
}
