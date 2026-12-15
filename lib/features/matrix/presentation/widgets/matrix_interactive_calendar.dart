import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_batch_toolbar.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_calendar_day_tile.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_drop_sheet.dart';

class MatrixInteractiveCalendar extends ConsumerStatefulWidget {
  const MatrixInteractiveCalendar({
    super.key,
    required this.person,
    required this.selectedMonth,
    required this.daysInMonth,
    required this.statusByDay,
    required this.session,
    required this.onTapDay,
  });

  final PersonelTableData person;
  final DateTime selectedMonth;
  final int daysInMonth;
  final Map<int, MatrixDayCell> statusByDay;
  final UserSessionState? session;
  final void Function(int day, MatrixDayCell? cell) onTapDay;

  @override
  ConsumerState<MatrixInteractiveCalendar> createState() =>
      _MatrixInteractiveCalendarState();
}

class _MatrixInteractiveCalendarState
    extends ConsumerState<MatrixInteractiveCalendar> {
  bool _batchMode = false;
  MatrixBatchActionMode _batchAction = MatrixBatchActionMode.add;
  final Set<int> _selectedDays = {};
  String? _selectedDuty;
  String? _selectedCardName;
  bool _busy = false;
  int? _draggingDay;

  bool get _canAdd =>
      MatrixDayTransferService.canAddFor(widget.person, widget.session);
  bool get _canRemove => MatrixDayTransferService.canRemoveFor(widget.session);
  List<String> get _duties => DutyOrLeaveType.dutiesForRole(
        isAdmin: widget.session?.isAdmin == true,
      );

  @override
  void didUpdateWidget(covariant MatrixInteractiveCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.person.id != widget.person.id ||
        oldWidget.selectedMonth.year != widget.selectedMonth.year ||
        oldWidget.selectedMonth.month != widget.selectedMonth.month) {
      _selectedDays.clear();
      _draggingDay = null;
      return;
    }
    _selectedDays.removeWhere(
      (d) =>
          d < 1 ||
          d > widget.daysInMonth ||
          (_batchAction == MatrixBatchActionMode.remove &&
              widget.statusByDay[d] == null),
    );
  }

  String _shortDutyCode(String duty) {
    final abbr = DutyAbbreviationMapper.getAbbreviation(duty).trim();
    if (abbr.isNotEmpty && abbr.length <= 4) return abbr;
    final clean = duty.trim();
    return clean.length <= 4 ? clean : clean.substring(0, 4);
  }

  String _statusForColor(MatrixDayCell? cell) {
    if (cell == null) return '';
    if (cell.displayCode == 'B') return 'beklemede';
    if (cell.displayCode == 'X') return 'GÖREVLİ';
    return switch (cell.displayCode) {
      'İZ' => 'İZİN',
      'İST' => 'İSTİRAHAT',
      'RAP' => 'RAPOR',
      'SVK' => 'SEVK',
      _ => '',
    };
  }

  void _toggleBatchMode() {
    setState(() {
      _batchMode = !_batchMode;
      _batchAction = MatrixBatchActionMode.add;
      _selectedDays.clear();
    });
  }

  Future<void> _handleDropToDay(int sourceDay, int targetDay) async {
    final session = widget.session;
    if (session == null || !_canAdd) return;
    await MatrixDayDropSheet.show(
      context,
      person: widget.person,
      sourceDate: DateTime(widget.selectedMonth.year, widget.selectedMonth.month, sourceDay),
      targetDate: DateTime(widget.selectedMonth.year, widget.selectedMonth.month, targetDay),
      sourceCell: widget.statusByDay[sourceDay],
      session: session,
    );
  }

  Future<void> _handleDropToRemove(int sourceDay) async {
    final session = widget.session;
    final entries = widget.statusByDay[sourceDay]?.entries ?? const [];
    if (session == null || !_canRemove || entries.isEmpty) return;
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.matrixCalendarRemoveRecordTitle),
        content: Text(
          l10n.matrixCalendarRemoveDayConfirm(
            widget.person.adSoyad,
            sourceDay,
            widget.selectedMonth.month,
            entries.length,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.matrixManageRemoveAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await MatrixDayTransferService.batchRemove(
      repo: ref.read(activityRepositoryProvider),
      entries: entries,
      session: session,
    );
    if (!mounted) return;
    if (res.removed > 0) {
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      AppNotifications.success(l10n.matrixCalendarRecordsRemoved(res.removed));
    } else if (res.failed > 0) {
      AppNotifications.error(l10n.matrixCalendarRemoveSingleFailed);
    }
  }

  Future<void> _applyBatch() async {
    final session = widget.session;
    if (session == null || _busy || _selectedDays.isEmpty) return;
    final l10n = context.l10n;
    final sorted = _selectedDays.toList()..sort();

    if (_batchAction == MatrixBatchActionMode.remove) {
      final entries = <MatrixDayEntry>[];
      for (final d in sorted) {
        entries.addAll(widget.statusByDay[d]?.entries ?? const []);
      }
      if (entries.isEmpty) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.matrixCalendarBatchRemoveTitle),
          content: Text(
            l10n.matrixCalendarBatchRemoveConfirm(
              widget.person.adSoyad,
              sorted.length,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.matrixManageRemoveAction),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      setState(() => _busy = true);
      final res = await MatrixDayTransferService.batchRemove(
        repo: ref.read(activityRepositoryProvider),
        entries: entries,
        session: session,
      );
      if (!mounted) return;
      if (res.removed > 0) {
        ref.invalidate(filteredActivitiesProvider);
        ref.invalidate(pendingAssignmentsProvider);
        AppNotifications.success(
          res.failed > 0
              ? l10n.matrixCalendarRecordsRemovedPartial(res.removed, res.failed)
              : l10n.matrixCalendarRecordsRemoved(res.removed),
        );
      } else if (res.failed > 0) {
        AppNotifications.error(
          l10n.matrixCalendarRecordsRemoveFailedCount(res.failed),
        );
      }
      setState(() {
        _busy = false;
        _batchMode = false;
        _selectedDays.clear();
      });
      return;
    }

    final duty = _selectedDuty;
    final cardName = _selectedCardName;
    if (duty == null || cardName == null) return;
    setState(() => _busy = true);
    final dates = sorted
        .where((d) => d >= 1 && d <= widget.daysInMonth)
        .map((d) => DateTime(widget.selectedMonth.year, widget.selectedMonth.month, d))
        .toList();
    final res = await MatrixDayTransferService.batchAssign(
      repo: ref.read(activityRepositoryProvider),
      person: widget.person,
      targetDates: dates,
      duty: duty,
      fallbackActivityName: cardName,
      session: session,
    );
    if (!mounted) return;
    if (res.succeeded > 0) {
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
    }
    final parts = <String>[l10n.matrixCalendarAddedDaysPart(res.succeeded)];
    if (res.conflicts > 0) parts.add(l10n.matrixDayConflictDaysPart(res.conflicts));
    if (res.failed > 0) parts.add(l10n.matrixDayFailedDaysPart(res.failed));
    final msg = '${parts.join(', ')}.';
    if (res.succeeded > 0) {
      AppNotifications.approvalResult(msg, pendingApproval: !session.isAdmin);
    } else if (res.failed > 0 && res.conflicts == 0) {
      AppNotifications.error(l10n.matrixCalendarAddFailedSummary(msg));
    } else {
      AppNotifications.warning(msg);
    }
    setState(() {
      _busy = false;
      _batchMode = false;
      _selectedDays.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekdayLabels = List.generate(
      7,
      (i) => DateFormat.E('tr_TR').format(DateTime(2024, 1, 1 + i)),
    );
    final leadingEmpty =
        DateTime(widget.selectedMonth.year, widget.selectedMonth.month).weekday - 1;
    final cellCount = ((leadingEmpty + widget.daysInMonth + 6) ~/ 7) * 7;
    final draggingHasData =
        _draggingDay != null && widget.statusByDay[_draggingDay!] != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.matrixMonthlyScheduleDays(widget.daysInMonth),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            if (_canAdd)
              ActionChip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  _batchMode ? Icons.close : Icons.bolt_rounded,
                  size: 15,
                  color: _batchMode ? context.accentOrOlive : null,
                ),
                label: Text(
                  _batchMode
                      ? context.l10n.matrixCalendarBatchOpenChip
                      : context.l10n.matrixCalendarBatchToggleChip,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                onPressed: _busy ? null : _toggleBatchMode,
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_batchMode)
          MatrixBatchToolbar(
            mode: _batchAction,
            canRemove: _canRemove,
            duties: _duties,
            selectedDuty: _selectedDuty,
            selectedCardName: _selectedCardName,
            selectedCount: _selectedDays.length,
            busy: _busy,
            onModeChanged: (m) => setState(() {
              _batchAction = m;
              _selectedDays.clear();
            }),
            onDutyChanged: (d) => setState(() => _selectedDuty = d),
            onCardNameChanged: (n) => setState(() => _selectedCardName = n),
            onApply: _applyBatch,
            onCancel: _toggleBatchMode,
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellExtent = (constraints.maxWidth - 36) / 7;
            return Column(
              key: const ValueKey('monthly-calendar-grid'),
              children: [
                Row(
                  children: weekdayLabels
                      .map((l) => Expanded(
                            child: Center(
                              child: Text(
                                l,
                                style: TextStyle(
                                  color: context.textMuted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cellCount,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    mainAxisExtent: cellExtent.clamp(34, 46),
                  ),
                  itemBuilder: (context, index) {
                    final day = index - leadingEmpty + 1;
                    if (day < 1 || day > widget.daysInMonth) {
                      return const SizedBox.shrink();
                    }
                    final cell = widget.statusByDay[day];
                    final label = cell == null
                        ? '-'
                        : (cell.displayCode == 'X' && cell.entries.isNotEmpty
                            ? _shortDutyCode(cell.entries.first.duty)
                            : cell.displayCode);
                    final now = DateTime.now();
                    final isToday = now.year == widget.selectedMonth.year &&
                        now.month == widget.selectedMonth.month &&
                        now.day == day;
                    return MatrixCalendarDayTile(
                      day: day,
                      cell: cell,
                      isToday: isToday,
                      statusKey: _statusForColor(cell),
                      label: label,
                      semanticsLabel: context.l10n.matrixDayNumber(
                        day,
                        cell != null ? ', $label' : context.l10n.matrixEmpty,
                      ),
                      batchMode: _batchMode,
                      isSelected: _selectedDays.contains(day),
                      isRemoveMode: _batchAction == MatrixBatchActionMode.remove,
                      canDrag: _canAdd,
                      onTap: () {
                        if (_batchMode) {
                          setState(() {
                            if (!_selectedDays.add(day)) _selectedDays.remove(day);
                          });
                        } else {
                          widget.onTapDay(day, cell);
                        }
                      },
                      onDropFromDay: (srcDay) => _handleDropToDay(srcDay, day),
                      onDragStateChanged: (d) {
                        if (_draggingDay != d) setState(() => _draggingDay = d);
                      },
                    );
                  },
                ),
                if (_canRemove && draggingHasData)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DragTarget<int>(
                      onAcceptWithDetails: (d) => _handleDropToRemove(d.data),
                      builder: (ctx, cand, _) {
                        final cs = Theme.of(ctx).colorScheme;
                        final active = cand.isNotEmpty;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active
                                ? cs.error
                                : cs.errorContainer.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: cs.error, width: active ? 2 : 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: active ? cs.onError : cs.error,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.matrixCalendarDropToRemove,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: active ? cs.onError : cs.error,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
