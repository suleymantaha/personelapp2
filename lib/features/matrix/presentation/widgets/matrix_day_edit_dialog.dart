import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

class MatrixDayEditResult {
  const MatrixDayEditResult({required this.duty, required this.note});

  final String duty;
  final String? note;
}

Future<MatrixDayEditResult?> showMatrixDayEditDialog(
  BuildContext context, {
  required MatrixDayEntry entry,
}) async {
  final l10n = context.l10n;
  final baseDuties = DutyOrLeaveType.dutiesForRole(isAdmin: true);
  final duties =
      baseDuties.contains(entry.duty) ? baseDuties : [entry.duty, ...baseDuties];
  var selectedDuty = entry.duty;
  final noteCtrl = TextEditingController(text: entry.note ?? '');

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(l10n.matrixManageEditDutyTitle(entry.activityName)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedDuty,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.matrixDayDutyStatusLabel,
                border: const OutlineInputBorder(),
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
              decoration: InputDecoration(
                labelText: l10n.matrixManageNoteLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonUpdateLabel),
          ),
        ],
      ),
    ),
  );
  final note = noteCtrl.text.trim();
  noteCtrl.dispose();
  if (confirmed != true) return null;
  return MatrixDayEditResult(
    duty: selectedDuty,
    note: note.isEmpty ? null : note,
  );
}
