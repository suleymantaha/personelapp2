import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_batch_toolbar.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_calendar_batch_actions.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_drop_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar_grid.dart';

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
              !(widget.statusByDay[d]?.hasRemovableAssignment ?? false)),
    );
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
      sourceDate: DateTime(
        widget.selectedMonth.year,
        widget.selectedMonth.month,
        sourceDay,
      ),
      targetDate: DateTime(
        widget.selectedMonth.year,
        widget.selectedMonth.month,
        targetDay,
      ),
      sourceCell: widget.statusByDay[sourceDay],
      session: session,
    );
  }

  Future<void> _handleDropToRemove(int sourceDay) async {
    final session = widget.session;
    final entries = widget.statusByDay[sourceDay]?.entries ?? const [];
    if (session == null || !_canRemove || entries.isEmpty) return;
    await runMatrixCalendarDropRemove(
      context: context,
      ref: ref,
      person: widget.person,
      selectedMonth: widget.selectedMonth,
      sourceDay: sourceDay,
      entries: entries,
      session: session,
    );
  }

  Future<void> _applyBatch() async {
    final session = widget.session;
    if (session == null || _busy || _selectedDays.isEmpty) return;
    final sorted = _selectedDays.toList()..sort();

    if (_batchAction == MatrixBatchActionMode.remove) {
      final ran = await runMatrixCalendarBatchRemove(
        context: context,
        ref: ref,
        person: widget.person,
        sortedDays: sorted,
        statusByDay: widget.statusByDay,
        session: session,
        onBusyStart: () => setState(() => _busy = true),
      );
      if (ran && mounted) {
        setState(() {
          _busy = false;
          _batchMode = false;
          _selectedDays.clear();
        });
      }
      return;
    }

    final duty = _selectedDuty;
    final cardName = _selectedCardName;
    if (duty == null || cardName == null) return;
    setState(() => _busy = true);
    await runMatrixCalendarBatchAssign(
      context: context,
      ref: ref,
      person: widget.person,
      selectedMonth: widget.selectedMonth,
      daysInMonth: widget.daysInMonth,
      sortedDays: sorted,
      duty: duty,
      cardName: cardName,
      session: session,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _batchMode = false;
        _selectedDays.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.matrixMonthlyScheduleDays(widget.daysInMonth),
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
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
        MatrixInteractiveCalendarGrid(
          selectedMonth: widget.selectedMonth,
          daysInMonth: widget.daysInMonth,
          statusByDay: widget.statusByDay,
          batchMode: _batchMode,
          isRemoveMode: _batchAction == MatrixBatchActionMode.remove,
          canDrag: _canAdd,
          canRemove: _canRemove,
          selectedDays: _selectedDays,
          draggingDay: _draggingDay,
          onTapDay: (day, cell) {
            if (_batchMode) {
              setState(() {
                if (!_selectedDays.add(day)) _selectedDays.remove(day);
              });
            } else {
              widget.onTapDay(day, cell);
            }
          },
          onDropFromDay: _handleDropToDay,
          onDragStateChanged: (d) {
            if (_draggingDay != d) setState(() => _draggingDay = d);
          },
          onDropToRemove: _handleDropToRemove,
        ),
      ],
    );
  }
}
