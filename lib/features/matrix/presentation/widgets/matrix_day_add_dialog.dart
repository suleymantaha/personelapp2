import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/task_team_confirmation.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_form/existing_activity_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_batch_toolbar.dart';

class MatrixDayAddDialog extends ConsumerStatefulWidget {
  const MatrixDayAddDialog({
    super.key,
    required this.person,
    required this.date,
    required this.session,
  });

  final PersonelTableData person;
  final DateTime date;
  final UserSessionState session;

  static Future<bool> show(
    BuildContext context, {
    required PersonelTableData person,
    required DateTime date,
    required UserSessionState session,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => MatrixDayAddDialog(
        person: person,
        date: date,
        session: session,
      ),
    );
    return saved == true;
  }

  @override
  ConsumerState<MatrixDayAddDialog> createState() => _MatrixDayAddDialogState();
}

class _MatrixDayAddDialogState extends ConsumerState<MatrixDayAddDialog> {
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  List<GunlukFaaliyetTableData> _existingActivities = const [];
  bool _loadingActivities = true;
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
    _loadExistingActivities();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingActivities() async {
    try {
      final list = await ref
          .read(activityRepositoryProvider)
          .getActivitiesByDate(_dateStr);
      if (!mounted) return;
      setState(() {
        _existingActivities = list;
        _useExistingCard = list.isNotEmpty;
        _selectedActivityId = null;
        _loadingActivities = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _existingActivities = const [];
        _useExistingCard = false;
        _selectedActivityId = null;
        _loadingActivities = false;
      });
    }
  }

  bool get _canSubmit {
    if (_loadingActivities || _saving) return false;
    if (_selectedDuty == null) return false;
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
    final repo = ref.read(activityRepositoryProvider);
    final initialPayload = [
      PersonnelAssignmentInput(
        personnelId: widget.person.id,
        duty: duty,
        note: noteText.isEmpty ? null : noteText,
      ),
    ];

    setState(() => _saving = true);
    try {
      final confirmed = await confirmTaskTeams(
        context: context,
        repository: repo,
        date: _dateStr,
        assignments: initialPayload,
        actor: widget.session,
      );
      if (confirmed == null || confirmed.isEmpty || !mounted) return;
      final item = confirmed.first;

      if (_useExistingCard) {
        await repo.addSingleAssignment(
          faaliyetId: _selectedActivityId!,
          personelId: item.personnelId,
          gorevVeyaIzin: item.duty,
          tarih: _dateStr,
          taskTeamId: item.teamId,
          isOutsideTeam: item.isOutsideTeam,
          aciklama: item.note,
          actor: widget.session,
        );
      } else {
        final matches = await repo.findMatchingActivities(
          faaliyetAdi: cardName,
          tarih: _dateStr,
          personnelAssignments: confirmed,
        );
        if (!mounted) return;
        if (matches.isNotEmpty) {
          final choice = await ExistingActivityDialog.show(context, matches);
          if (choice == null || !mounted) return;
          if (choice.action == ExistingActivityAction.merge) {
            final mergeRes = await repo.mergeAssignmentsIntoActivity(
              expectedDate: _dateStr,
              activityId: choice.activityId!,
              personnelAssignments: confirmed,
              updateDifferentAssignments: choice.updateDifferentAssignments,
              actor: widget.session,
            );
            if (mergeRes.addedCount == 0 &&
                mergeRes.updatedCount == 0 &&
                mergeRes.conflictSkippedCount > 0) {
              throw AssignmentConflictException(
                l10n.assignmentConflictHasDutyOrRecord(_dateStr),
                code: 'has_duty_or_record',
                date: _dateStr,
                personnelId: item.personnelId,
              );
            }
          } else {
            await repo.assignOrMoveOnMatrixDate(
              personelId: item.personnelId, targetDate: _dateStr,
              duty: item.duty, actor: widget.session, newActivityName: cardName,
              note: item.note, taskTeamId: item.teamId, isOutsideTeam: item.isOutsideTeam,
            );
          }
        } else {
          await repo.assignOrMoveOnMatrixDate(
            personelId: item.personnelId, targetDate: _dateStr,
            duty: item.duty, actor: widget.session, newActivityName: cardName,
            note: item.note, taskTeamId: item.teamId, isOutsideTeam: item.isOutsideTeam,
          );
        }
      }

      if (!mounted) return;
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      final isCommander = !widget.session.isAdmin;
      AppNotifications.approvalResult(
        isCommander
            ? l10n.matrixDayRecordSentForApproval
            : l10n.matrixDayRecordAddedForPerson(widget.person.adSoyad),
        pendingApproval: isCommander,
      );
      Navigator.of(context).pop(true);
    } on AssignmentConflictException {
      if (!mounted) return;
      AppNotifications.warning(
        l10n.matrixDayConflictWarning(widget.person.adSoyad, _dateStr),
      );
    } catch (e) {
      if (!mounted) return;
      AppNotifications.error(l10n.matrixDayAddFailed(e.toString()));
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
                    onSelectionChanged: (s) =>
                        setState(() => _useExistingCard = s.first),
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
                    onChanged: (v) => setState(() {
                      _selectedActivityId = v;
                      _cardError = null;
                    }),
                  )
                else ...[
                  TextField(
                    controller: _nameController,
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
                            onPressed: () {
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
                  onChanged: (v) => setState(() {
                    _selectedDuty = v;
                    _dutyError = null;
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteController,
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
