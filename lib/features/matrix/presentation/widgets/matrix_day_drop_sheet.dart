import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_transfer_service.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_add_dialog.dart';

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
  }) {
    return showModalBottomSheet<void>(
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
  }

  @override
  ConsumerState<MatrixDayDropSheet> createState() => _MatrixDayDropSheetState();
}

class _MatrixDayDropSheetState extends ConsumerState<MatrixDayDropSheet> {
  List<GunlukFaaliyetTableData> _targetActivities = const [];
  bool _loading = true;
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _targetActivities = const [];
        _loading = false;
      });
    }
  }

  Future<void> _execute({
    required bool move,
    int? targetActivityId,
    String? targetActivityName,
  }) async {
    if (_busy) return;
    final duty = _selectedDuty;
    if (duty == null) {
      AppNotifications.warning('Önce görev veya durum seçin.');
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(activityRepositoryProvider);
    final source = _primarySource;

    final result = source != null
        ? await MatrixDayTransferService.transferEntry(
            repo: repo,
            person: widget.person,
            sourceEntry: source,
            targetDate: widget.targetDate,
            move: move,
            session: widget.session,
            targetActivityId: targetActivityId,
            targetActivityName: targetActivityName,
            overrideDuty: duty,
            preferExistingSingleCard: targetActivityId == null,
          )
        : await MatrixDayTransferService.assignToDate(
            repo: repo,
            person: widget.person,
            targetDate: widget.targetDate,
            duty: duty,
            session: widget.session,
            existingActivityId: targetActivityId,
            newActivityName: targetActivityName,
          );

    if (!mounted) return;
    if (result.isSuccess) {
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      final targetStr = DateFormat('dd.MM').format(widget.targetDate);
      AppNotifications.approvalResult(
        !widget.session.isAdmin
            ? '$targetStr kaydı yönetici onayına gönderildi.'
            : (move ? '$targetStr tarihine taşındı.' : '$targetStr tarihine eklendi.'),
        pendingApproval: !widget.session.isAdmin,
      );
      Navigator.of(context).pop();
      return;
    }

    setState(() => _busy = false);
    if (result.outcome == MatrixAssignOutcome.conflict) {
      AppNotifications.warning(
        'Çakışma: ${widget.person.adSoyad} için hedef günde başka bir kayıt var.',
      );
    } else {
      AppNotifications.error('İşlem başarısız: ${result.errorMessage ?? ''}');
    }
  }

  Future<void> _openNewCardDialog() async {
    final saved = await MatrixDayAddDialog.show(
      context,
      person: widget.person,
      date: widget.targetDate,
      session: widget.session,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                  'Kaynak: ${source.activityName} (${source.duty})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 12),
            if (_canMove) ...[
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.copy_rounded, size: 16),
                      label: Text('Kopyala'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.drive_file_move_outlined, size: 16),
                      label: Text('Taşı'),
                    ),
                  ],
                  selected: {_moveMode},
                  onSelectionChanged: _busy
                      ? null
                      : (s) => setState(() => _moveMode = s.first),
                ),
              ),
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<String>(
              initialValue: _selectedDuty,
              isExpanded: true,
              hint: const Text('Görev seçin'),
              isDense: true,
              decoration: const InputDecoration(
                labelText: 'Görev / Durum',
                border: OutlineInputBorder(),
              ),
              items: _duties
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(d, overflow: TextOverflow.ellipsis),
                    ),
                  )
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
                  label: Text(_moveMode ? 'Buraya Taşı' : 'Buraya Kopyala'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Hedef Günün Görev Kartları',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
            else if (_targetActivities.isEmpty)
              Text(
                'Bu günde henüz faaliyet kartı yok.',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _targetActivities
                    .map(
                      (act) => ActionChip(
                        avatar: const Icon(Icons.assignment_turned_in_outlined, size: 16),
                        label: Text(act.faaliyetAdi),
                        onPressed: (_busy || _selectedDuty == null)
                            ? null
                            : () => _execute(
                                  move: _moveMode,
                                  targetActivityId: act.id,
                                ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _openNewCardDialog,
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Yeni Görev Kartı Oluştur'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
