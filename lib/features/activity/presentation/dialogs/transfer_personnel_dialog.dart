import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/transfer_target_picker.dart';

/// Açılır diyalog: [assignment] sahibi personeli, [sourceActivity] ile
/// aynı tarihteki başka bir faaliyet kartına taşır.
///
/// `true` → başarılı taşıma, `false/null` → iptal veya başarısız.
Future<bool?> showTransferPersonnelDialog(
  BuildContext context, {
  required GunlukFaaliyetTableData sourceActivity,
  required FaaliyetPersonelAtamaTableData assignment,
  required String personnelDisplayName,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => TransferPersonnelDialog(
      sourceActivity: sourceActivity,
      assignment: assignment,
      personnelDisplayName: personnelDisplayName,
    ),
  );
}

class TransferPersonnelDialog extends ConsumerStatefulWidget {
  const TransferPersonnelDialog({
    required this.sourceActivity,
    required this.assignment,
    required this.personnelDisplayName,
    super.key,
  });

  final GunlukFaaliyetTableData sourceActivity;
  final FaaliyetPersonelAtamaTableData assignment;
  final String personnelDisplayName;

  @override
  ConsumerState<TransferPersonnelDialog> createState() =>
      _TransferPersonnelDialogState();
}

class _TransferPersonnelDialogState
    extends ConsumerState<TransferPersonnelDialog> {
  int? _selectedTargetId;
  bool _isTransferring = false;
  bool _createNewActivity = false;
  final _newActivityNameController = TextEditingController();

  @override
  void dispose() {
    _newActivityNameController.dispose();
    super.dispose();
  }

  Future<void> _submit(UserSessionState? session) async {
    setState(() => _isTransferring = true);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    try {
      if (session == null) throw StateError(l10n.authSessionFailed);
      final repository = ref.read(activityRepositoryProvider);
      final result = _createNewActivity
          ? await repository.createActivityAndTransferPersonnel(
              assignmentId: widget.assignment.id,
              activityName: _newActivityNameController.text,
              actor: session,
            )
          : await repository.transferPersonnelBetweenActivities(
              assignmentId: widget.assignment.id,
              targetActivityId: _selectedTargetId!,
              actor: session,
            );
      if (!mounted) return;
      navigator.pop(result.moved);
      if (result.moved) {
        AppNotifications.success(
          l10n.transferPersonnelSuccess(widget.personnelDisplayName),
        );
      } else {
        AppNotifications.warning(
          result.localizedReason(l10n) ?? l10n.transferPersonnelFailed,
        );
      }
    } catch (e) {
      if (!mounted) return;
      AppNotifications.error(l10n.transferPersonnelError('$e'));
      navigator.pop(false);
    } finally {
      if (mounted) setState(() => _isTransferring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(filteredActivitiesProvider);
    final session = ref.watch(userSessionProvider);
    final l10n = context.l10n;
    final canSubmit = !_isTransferring &&
        (_selectedTargetId != null ||
            (_createNewActivity &&
                _newActivityNameController.text.trim().isNotEmpty));

    return PopScope(
      canPop: !_isTransferring,
      child: AbsorbPointer(
        absorbing: _isTransferring,
        child: AlertDialog(
          scrollable: true,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(
                Icons.person_pin_rounded,
                color: context.accentOrOlive,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.transferPersonnelTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      widget.personnelDisplayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: TransferTargetPicker(
            sourceActivity: widget.sourceActivity,
            activitiesAsync: activitiesAsync,
            selectedTargetId: _selectedTargetId,
            createNewActivity: _createNewActivity,
            newActivityNameController: _newActivityNameController,
            targetKeyPrefix: 'personnel-transfer-target',
            createButtonKey: const Key('personnel-transfer-create-activity'),
            newNameFieldKey: const Key('personnel-transfer-new-activity-name'),
            onSelectTarget: (val) => setState(() {
              _selectedTargetId = val;
              _createNewActivity = false;
            }),
            onStartCreateNew: () => setState(() {
              _createNewActivity = true;
              _selectedTargetId = null;
            }),
            onNewNameChanged: () => setState(() {}),
          ),
          actions: [
            TextButton(
              onPressed: _isTransferring
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel.toUpperCase()),
            ),
            FilledButton.icon(
              key: const Key('personnel-transfer-confirm'),
              icon: _isTransferring
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.person_pin_rounded, size: 18),
              label: Text(l10n.transferPersonnelButton),
              onPressed: canSubmit ? () => _submit(session) : null,
            ),
          ],
        ),
      ),
    );
  }
}
