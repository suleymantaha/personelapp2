import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import '../widgets/activity_form/activity_duty_picker.dart';

class EditAssignmentForm extends ConsumerStatefulWidget {
  const EditAssignmentForm({
    required this.assignment,
    required this.personnelName,
    required this.isAdmin,
    required this.asSheet,
    super.key,
  });

  final FaaliyetPersonelAtamaTableData assignment;
  final String personnelName;
  final bool isAdmin;
  final bool asSheet;

  @override
  ConsumerState<EditAssignmentForm> createState() => _EditAssignmentFormState();
}

class _EditAssignmentFormState extends ConsumerState<EditAssignmentForm> {
  bool _saving = false;
  late String _selectedDuty;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final existingDuty = widget.assignment.gorevVeyaIzin.trim();
    _selectedDuty =
        existingDuty.isNotEmpty ? existingDuty : DutyOrLeaveType.gorevli;
    _noteController = TextEditingController(
      text: widget.assignment.aciklama ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<String> _availableDuties() {
    final base = DutyOrLeaveType.dutiesForRole(isAdmin: widget.isAdmin);
    return base.contains(_selectedDuty) ? base : [_selectedDuty, ...base];
  }

  Future<void> _pickDuty() async {
    final duty = await showActivityDutyPicker(
      context,
      title: context.l10n.activityDutyForPersonnel(widget.personnelName),
      duties: _availableDuties(),
      keyPrefix: widget.asSheet ? 'sheet-edit-duty' : 'edit-assignment-duty',
      selectedDuty: _selectedDuty,
    );
    if (duty != null && mounted) setState(() => _selectedDuty = duty);
  }

  Future<void> _saveAssignment() async {
    if (_saving) return;
    final actor = ref.read(userSessionProvider);
    if (actor == null) return;
    final note = _noteController.text.trim();
    final newStatus =
        actor.isAdmin ? AssignmentStatus.onaylandi : AssignmentStatus.beklemede;
    setState(() => _saving = true);
    try {
      await ref.read(activityRepositoryProvider).updateAssignmentDetails(
            assignmentId: widget.assignment.id,
            gorevVeyaIzin: _selectedDuty,
            aciklama: note.isNotEmpty ? note : null,
            newStatus: newStatus,
            actor: actor,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on AssignmentConflictException catch (error) {
      if (mounted) AppNotifications.error(error.localizedMessage(context.l10n));
    } catch (error) {
      if (mounted) {
        AppNotifications.error(context.l10n.commonErrorWithDetails('$error'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildFields(BuildContext context, {required double verticalPad}) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _saving ? null : _pickDuty,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: context.l10n.activityDutyOrLeaveType,
              suffixIcon: const Icon(Icons.arrow_drop_down),
              border: border,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: verticalPad),
            ),
            child: Row(
              children: [
                Icon(Icons.assignment_ind_outlined, size: 20, color: context.accentOrOlive),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedDuty,
                    style: TextStyle(
                      fontSize: widget.asSheet ? 16 : 15,
                      fontWeight: widget.asSheet ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: context.l10n.activityDutyNoteOptional,
            hintText: context.l10n.activityDutyNoteHint,
            border: border,
            contentPadding: EdgeInsets.symmetric(horizontal: widget.asSheet ? 14 : 12, vertical: verticalPad),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_saving,
        child: AbsorbPointer(
          absorbing: _saving,
          child: widget.asSheet ? _buildSheet(context) : _buildDialog(context),
        ),
      );

  Widget _buildDialog(BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Icon(Icons.edit_note, color: context.accentOrOlive),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.activityDutyChange, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.personnelName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textSecondary)),
              const SizedBox(height: 14),
              _buildFields(context, verticalPad: 12),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: Text(context.l10n.commonCancel.toUpperCase())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.accentOrOlive, foregroundColor: context.onAccentOrOlive,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _saving ? null : _saveAssignment,
            child: Text(context.l10n.commonSave.toUpperCase()),
          ),
        ],
      );

  Widget _buildSheet(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit_note, color: context.accentOrOlive, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.activityDutyChange, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(widget.personnelName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _buildFields(context, verticalPad: 14),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(context.l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveAssignment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.accentOrOlive, foregroundColor: context.onAccentOrOlive,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(context.l10n.commonSave, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
