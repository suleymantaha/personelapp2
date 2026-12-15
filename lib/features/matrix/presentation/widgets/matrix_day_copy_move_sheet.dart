import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';

class MatrixDayCopyMoveSheet extends ConsumerStatefulWidget {
  const MatrixDayCopyMoveSheet({
    super.key,
    required this.person,
    required this.sourceDate,
    required this.entry,
    required this.statusByDay,
    required this.session,
  });

  final PersonelTableData person;
  final DateTime sourceDate;
  final MatrixDayEntry entry;
  final Map<int, MatrixDayCell> statusByDay;
  final UserSessionState session;

  static Future<bool> show(
    BuildContext context, {
    required PersonelTableData person,
    required DateTime sourceDate,
    required MatrixDayEntry entry,
    required Map<int, MatrixDayCell> statusByDay,
    required UserSessionState session,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => MatrixDayCopyMoveSheet(
        person: person,
        sourceDate: sourceDate,
        entry: entry,
        statusByDay: statusByDay,
        session: session,
      ),
    );
    return result == true;
  }

  @override
  ConsumerState<MatrixDayCopyMoveSheet> createState() =>
      _MatrixDayCopyMoveSheetState();
}

class _MatrixDayCopyMoveSheetState
    extends ConsumerState<MatrixDayCopyMoveSheet> {
  final Set<int> _selectedDays = {};
  bool _moveMode = false;
  bool _busy = false;

  bool get _canMove =>
      MatrixDayTransferService.canRemoveFor(widget.session) &&
      widget.entry.assignmentId != null;

  int get _daysInMonth =>
      DateTime(widget.sourceDate.year, widget.sourceDate.month + 1, 0).day;

  void _toggleDay(int day) {
    if (day == widget.sourceDate.day) return;
    setState(() {
      if (_moveMode) {
        if (_selectedDays.contains(day)) {
          _selectedDays.clear();
        } else {
          _selectedDays
            ..clear()
            ..add(day);
        }
      } else {
        if (!_selectedDays.add(day)) _selectedDays.remove(day);
      }
    });
  }

  Future<void> _apply() async {
    if (_busy || _selectedDays.isEmpty) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    final repo = ref.read(activityRepositoryProvider);
    final sortedDays = _selectedDays.toList()..sort();

    if (_moveMode) {
      final targetDate = DateTime(
        widget.sourceDate.year,
        widget.sourceDate.month,
        sortedDays.first,
      );
      final res = await MatrixDayTransferService.transferEntry(
        repo: repo,
        person: widget.person,
        sourceEntry: widget.entry,
        targetDate: targetDate,
        move: true,
        session: widget.session,
        preferExistingSingleCard: true,
      );
      if (!mounted) return;
      if (res.isSuccess) {
        ref.invalidate(filteredActivitiesProvider);
        ref.invalidate(pendingAssignmentsProvider);
        AppNotifications.success(
          l10n.matrixDayMovedToDate(DateFormat('dd.MM').format(targetDate)),
        );
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _busy = false);
      AppNotifications.warning(
        res.outcome == MatrixAssignOutcome.conflict
            ? l10n.matrixDayTargetConflict
            : l10n.matrixDayMoveFailed(res.errorMessage ?? ''),
      );
      return;
    }

    final dates = sortedDays
        .map((d) => DateTime(widget.sourceDate.year, widget.sourceDate.month, d))
        .toList();
    final res = await MatrixDayTransferService.batchAssign(
      repo: repo,
      person: widget.person,
      targetDates: dates,
      duty: widget.entry.duty,
      fallbackActivityName: widget.entry.activityName,
      session: widget.session,
      note: widget.entry.note,
    );
    if (!mounted) return;
    if (res.succeeded > 0) {
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
    }
    final parts = <String>[l10n.matrixDayCopiedDaysPart(res.succeeded)];
    if (res.conflicts > 0) parts.add(l10n.matrixDayConflictDaysPart(res.conflicts));
    if (res.failed > 0) parts.add(l10n.matrixDayFailedDaysPart(res.failed));
    final summary = '${parts.join(', ')}.';
    if (res.succeeded > 0) {
      AppNotifications.approvalResult(
        summary,
        pendingApproval: !widget.session.isAdmin,
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
      if (res.failed > 0 && res.conflicts == 0) {
        AppNotifications.error(l10n.matrixDayCopyFailedSummary(summary));
      } else {
        AppNotifications.warning(summary);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final monthLabel = DateFormat('MMMM yyyy', 'tr_TR').format(widget.sourceDate);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.entry.activityName} (${widget.entry.duty})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${widget.person.adSoyad} • $monthLabel',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_canMove) ...[
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(l10n.matrixDayCopyMultiSegment),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.drive_file_move_outlined, size: 16),
                    label: Text(l10n.matrixDayMoveSingleSegment),
                  ),
                ],
                selected: {_moveMode},
                onSelectionChanged: (s) => setState(() {
                  _moveMode = s.first;
                  if (_moveMode && _selectedDays.length > 1) {
                    final first = _selectedDays.first;
                    _selectedDays
                      ..clear()
                      ..add(first);
                  }
                }),
              ),
              const SizedBox(height: 12),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                mainAxisExtent: 38,
              ),
              itemBuilder: (ctx, i) {
                final day = i + 1;
                final isSource = day == widget.sourceDate.day;
                final isSelected = _selectedDays.contains(day);
                final existing = widget.statusByDay[day];
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: isSource || _busy ? null : () => _toggleDay(day),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.accentOrOlive
                          : (isSource
                              ? context.accentSubtleBg
                              : Theme.of(ctx).colorScheme.surfaceContainerLow),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSource
                            ? context.accentOrOlive
                            : Theme.of(ctx).colorScheme.outlineVariant,
                        width: isSource || isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? context.onAccentOrOlive
                                : Theme.of(ctx).colorScheme.onSurface,
                          ),
                        ),
                        if (existing != null)
                          Text(
                            existing.displayCode,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? context.onAccentOrOlive
                                  : Theme.of(ctx).hintColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (_busy || _selectedDays.isEmpty) ? null : _apply,
                child: Text(
                  _moveMode
                      ? l10n.matrixDayMoveToSelectedButton
                      : l10n.matrixDayCopyToSelectedCountButton(
                          _selectedDays.length,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
