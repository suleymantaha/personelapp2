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
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_add_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_copy_move_sheet.dart';

class MatrixDayManagementSheet extends ConsumerStatefulWidget {
  const MatrixDayManagementSheet({
    super.key,
    required this.person,
    required this.date,
    required this.cell,
    required this.session,
    this.statusByDay = const {},
  });

  final PersonelTableData person;
  final DateTime date;
  final MatrixDayCell? cell;
  final UserSessionState? session;
  final Map<int, MatrixDayCell> statusByDay;

  static Future<void> show(
    BuildContext context, {
    required PersonelTableData person,
    required DateTime date,
    required MatrixDayCell? cell,
    required UserSessionState? session,
    Map<int, MatrixDayCell> statusByDay = const {},
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => MatrixDayManagementSheet(
        person: person,
        date: date,
        cell: cell,
        session: session,
        statusByDay: statusByDay,
      ),
    );
  }

  @override
  ConsumerState<MatrixDayManagementSheet> createState() =>
      _MatrixDayManagementSheetState();
}

class _MatrixDayManagementSheetState
    extends ConsumerState<MatrixDayManagementSheet> {
  bool _busy = false;

  bool get _isAdmin => widget.session?.isAdmin == true;

  bool get _canAdd {
    final s = widget.session;
    if (s == null || !widget.person.aktif || widget.person.isDemo) return false;
    if (s.isAdmin) return true;
    return s.timId != null && widget.person.timId == s.timId;
  }

  Future<void> _openAddDialog() async {
    final session = widget.session;
    if (session == null) return;
    final saved = await MatrixDayAddDialog.show(
      context,
      person: widget.person,
      date: widget.date,
      session: session,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  Future<void> _copyOrMoveEntry(MatrixDayEntry entry) async {
    final session = widget.session;
    if (session == null || !_canAdd) return;
    final done = await MatrixDayCopyMoveSheet.show(
      context,
      person: widget.person,
      sourceDate: widget.date,
      entry: entry,
      statusByDay: widget.statusByDay,
      session: session,
    );
    if (done && mounted) Navigator.of(context).pop();
  }

  Future<void> _editEntry(MatrixDayEntry entry) async {
    final session = widget.session;
    final assignmentId = entry.assignmentId;
    if (session == null || !_isAdmin || assignmentId == null) return;

    final baseDuties = DutyOrLeaveType.dutiesForRole(isAdmin: true);
    final duties = baseDuties.contains(entry.duty)
        ? baseDuties
        : [entry.duty, ...baseDuties];
    var selectedDuty = entry.duty;
    final noteCtrl = TextEditingController(text: entry.note ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Görevi Düzenle • ${entry.activityName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedDuty,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Görev / Durum',
                  border: OutlineInputBorder(),
                ),
                items: duties
                    .map(
                      (d) => DropdownMenuItem(
                        value: d,
                        child: Text(d, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedDuty = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Güncelle'),
            ),
          ],
        ),
      ),
    );
    final note = noteCtrl.text.trim();
    noteCtrl.dispose();
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(activityRepositoryProvider).updateAssignmentDetails(
            assignmentId: assignmentId,
            gorevVeyaIzin: selectedDuty,
            newStatus: entry.assignmentStatus,
            aciklama: note.isEmpty ? null : note,
            actor: session,
          );
      if (!mounted) return;
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      AppNotifications.success('Atama güncellendi.');
      Navigator.of(context).pop();
    } on AssignmentConflictException {
      if (!mounted) return;
      AppNotifications.warning(
        'Çakışma: bu personelin ${entry.sourceDate} tarihinde başka bir kaydı var.',
      );
    } catch (e) {
      if (!mounted) return;
      AppNotifications.error('Güncellenemedi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeEntry(MatrixDayEntry entry) async {
    final session = widget.session;
    final assignmentId = entry.assignmentId;
    if (session == null || !_isAdmin || assignmentId == null) return;

    final warningText = entry.isContinuationDay
        ? '${widget.person.adSoyad}, "${entry.activityName}" kartından çıkarılacak.\n\n'
            'Uyarı: Bu kayıt ${entry.sourceDate} tarihli görevden devrediyor; '
            'çıkarırsanız her iki gündeki kayıt da silinir.'
        : '${widget.person.adSoyad}, "${entry.activityName}" (${entry.sourceDate}) kartından çıkarılsın mı?';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Personeli Çıkar'),
        content: Text(warningText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Çıkar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final repo = ref.read(activityRepositoryProvider);
      await repo.deleteAssignment(assignmentId, actor: session);
      final remaining = await repo.countAssignmentsForActivity(entry.activityId);
      if (remaining == 0 && mounted) {
        final deleteEmpty = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Boş Kartı Temizle'),
            content: Text(
              '"${entry.activityName}" kartında başka personel kalmadı. '
              'Boş faaliyet kartını da silmek ister misiniz?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Kalsın'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Kartı Sil'),
              ),
            ],
          ),
        );
        if (deleteEmpty == true && mounted) {
          await repo.deleteActivity(activityId: entry.activityId, actor: session);
        }
      }
      if (!mounted) return;
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      AppNotifications.success('${widget.person.adSoyad} karttan çıkarıldı.');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      AppNotifications.error('Çıkarılamadı: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.cell?.entries ?? const <MatrixDayEntry>[];
    final dateText = DateFormat('dd.MM.yyyy').format(widget.date);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.person.adSoyad} • $dateText',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (widget.person.rutbe.isNotEmpty)
              Text(
                widget.person.rutbe,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Bu tarihte kayıtlı görev veya izin yok.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              ...entries.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.activityName),
                  subtitle: Text(
                    context.l10n.monthlyMatrixOriginalDate(
                          entry.duty,
                          entry.sourceDate,
                        ) +
                        (entry.isContinuationDay
                            ? '\n${context.l10n.monthlyMatrixContinuedFromPreviousDay}'
                            : '') +
                        ((entry.note?.trim().isNotEmpty ?? false)
                            ? '\nNot: ${entry.note!.trim()}'
                            : ''),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        MatrixDayCell.codeForDuty(
                          entry.duty,
                          isPending: entry.isPending,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (_canAdd && entry.activityId > 0)
                        IconButton(
                          tooltip: 'Başka güne kopyala / taşı',
                          icon: const Icon(Icons.copy_all_outlined, size: 20),
                          onPressed: _busy ? null : () => _copyOrMoveEntry(entry),
                        ),
                      if (_isAdmin && entry.assignmentId != null) ...[
                        IconButton(
                          tooltip: 'Görevi düzenle',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: _busy ? null : () => _editEntry(entry),
                        ),
                        IconButton(
                          tooltip: 'Personeli çıkar',
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: _busy ? null : () => _removeEntry(entry),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (_canAdd) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _openAddDialog,
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: Text(
                    entries.isEmpty
                        ? 'Bu Güne Kayıt Ekle'
                        : 'Bu Güne Başka Kayıt Ekle',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
