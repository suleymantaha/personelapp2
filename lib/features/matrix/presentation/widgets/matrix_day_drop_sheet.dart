import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_add_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_empty_card_cleanup.dart';

class MatrixDayDropSheet extends ConsumerStatefulWidget {
  const MatrixDayDropSheet({
    super.key,
    required this.person,
    required this.sourceDate,
    required this.targetDate,
    required this.sourceCell,
    required this.session,
  });

  final PersonelTableData person;
  final DateTime sourceDate;
  final DateTime targetDate;
  final MatrixDayCell? sourceCell;
  final UserSessionState session;

  static Future<void> show(
    BuildContext context, {
    required PersonelTableData person,
    required DateTime sourceDate,
    required DateTime targetDate,
    required MatrixDayCell? sourceCell,
    required UserSessionState session,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => MatrixDayDropSheet(
          person: person,
          sourceDate: sourceDate,
          targetDate: targetDate,
          sourceCell: sourceCell,
          session: session,
        ),
      );

  @override
  ConsumerState<MatrixDayDropSheet> createState() => _MatrixDayDropSheetState();
}

class _MatrixDayDropSheetState extends ConsumerState<MatrixDayDropSheet> {
  List<GunlukFaaliyetTableData> _targetActivities = const [];
  bool _loading = true;
  bool _loadError = false;
  bool _busy = false;
  String? _selectedDuty;
  bool _moveMode = false;

  MatrixDayEntry? get _primarySource =>
      widget.sourceCell?.entries.isNotEmpty == true
          ? widget.sourceCell!.entries.first
          : null;

  bool get _canMove =>
      MatrixDayTransferService.canRemoveFor(widget.session) &&
      _primarySource?.assignmentId != null;

  List<String> get _duties =>
      DutyOrLeaveType.dutiesForRole(isAdmin: widget.session.isAdmin);

  @override
  void initState() {
    super.initState();
    final sourceDuty = _primarySource?.duty;
    _selectedDuty =
        (sourceDuty != null && _duties.contains(sourceDuty)) ? sourceDuty : null;
    _loadTargetActivities();
  }

  Future<void> _loadTargetActivities() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(widget.targetDate);
      final list = await ref
          .read(activityRepositoryProvider)
          .getActivitiesByDate(dateStr);
      if (!mounted) return;
      setState(() {
        _targetActivities = list;
        _loading = false;
      });
    } catch (error) {
      debugPrint('MatrixDayDropSheet load target activities failed: $error');
      if (!mounted) return;
      setState(() {
        _targetActivities = const [];
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _execute({required bool move, int? targetActivityId}) async {
    if (_busy) return;
    final l10n = context.l10n;
    final duty = _selectedDuty;
    if (duty == null) {
      AppNotifications.warning(l10n.matrixDropSelectDutyFirst);
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(activityRepositoryProvider);
    final source = _primarySource;

    final result = source != null
        ? await MatrixDayTransferService.transferEntry(
            repo: repo, person: widget.person, sourceEntry: source,
            targetDate: widget.targetDate, move: move, session: widget.session,
            targetActivityId: targetActivityId, overrideDuty: duty,
            preferExistingSingleCard: targetActivityId == null,
          )
        : await MatrixDayTransferService.assignToDate(
            repo: repo, person: widget.person, targetDate: widget.targetDate,
            duty: duty, session: widget.session,
            existingActivityId: targetActivityId,
          );

    if (!mounted) return;
    if (result.isSuccess) {
      if (result.emptiedSourceActivityId != null && source != null) {
        await promptAndDeleteEmptyActivities(
          context,
          repo: repo,
          session: widget.session,
          emptied: [(activityId: result.emptiedSourceActivityId!, activityName: source.activityName)],
        );
      }
      if (!mounted) return;
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      final targetStr = DateFormat('dd.MM').format(widget.targetDate);
      AppNotifications.approvalResult(
        !widget.session.isAdmin
            ? l10n.matrixDropSentForApproval(targetStr)
            : (move
                ? l10n.matrixDayMovedToDate(targetStr)
                : l10n.matrixDropAddedToDate(targetStr)),
        pendingApproval: !widget.session.isAdmin,
      );
      Navigator.of(context).pop();
      return;
    }

    setState(() => _busy = false);
    if (result.outcome == MatrixAssignOutcome.conflict) {
      AppNotifications.warning(
        l10n.matrixDropConflictPersonTarget(widget.person.adSoyad),
      );
    } else {
      AppNotifications.error(
        l10n.matrixDropActionFailed(result.errorMessage ?? ''),
      );
    }
  }

  Future<void> _openNewCardDialog() async {
    final source = _primarySource;
    final saved = await MatrixDayAddDialog.show(
      context,
      person: widget.person, date: widget.targetDate, session: widget.session,
      initialDuty: _selectedDuty, initialNote: source?.note,
      moveFromAssignmentId: _moveMode && _canMove ? source?.assignmentId : null,
      sourceActivityName: source?.activityName, forceNewCard: true,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  Widget _buildTargetCards(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_loadError) {
      return Row(children: [
        Expanded(
          child: Text(
            l10n.commonError,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ),
        TextButton(
          onPressed: _busy ? null : _loadTargetActivities,
          child: Text(l10n.commonTryAgain),
        ),
      ]);
    }
    if (_targetActivities.isEmpty) {
      return Text(
        l10n.matrixDropNoCardsOnDay,
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final act in _targetActivities)
          ActionChip(
            avatar: const Icon(Icons.assignment_turned_in_outlined, size: 16),
            label: Text(act.faaliyetAdi),
            onPressed: (_busy || _selectedDuty == null)
                ? null
                : () => _execute(move: _moveMode, targetActivityId: act.id),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final srcStr = DateFormat('dd.MM').format(widget.sourceDate);
    final dstStr = DateFormat('dd.MM.yyyy').format(widget.targetDate);
    final source = _primarySource;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.person.adSoyad} • $srcStr → $dstStr',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (source != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.matrixDropSourceInfo(source.activityName, source.duty),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 12),
            if (_canMove) ...[
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: Text(l10n.matrixDropCopySegment),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.drive_file_move_outlined, size: 16),
                      label: Text(l10n.matrixDropMoveSegment),
                    ),
                  ],
                  selected: {_moveMode},
                  onSelectionChanged:
                      _busy ? null : (s) => setState(() => _moveMode = s.first),
                ),
              ),
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<String>(
              initialValue: _selectedDuty,
              isExpanded: true,
              hint: Text(l10n.matrixDropSelectDutyHint),
              isDense: true,
              decoration: InputDecoration(
                labelText: l10n.matrixDayDutyStatusLabel,
                border: const OutlineInputBorder(),
              ),
              items: _duties
                  .map((d) => DropdownMenuItem(
                        value: d,
                        child: Text(d, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged:
                  _busy ? null : (v) => setState(() => _selectedDuty = v),
            ),
            if (source != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_busy || _selectedDuty == null)
                      ? null
                      : () => _execute(move: _moveMode),
                  icon: Icon(
                    _moveMode
                        ? Icons.drive_file_move_outlined
                        : Icons.copy_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _moveMode
                        ? l10n.matrixDropMoveHereButton
                        : l10n.matrixDropCopyHereButton,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.matrixDropTargetDayCardsHeader,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            _buildTargetCards(context),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _openNewCardDialog,
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: Text(l10n.matrixDropCreateNewCardButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
