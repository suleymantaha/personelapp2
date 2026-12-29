import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/transfer_target_picker.dart';

/// Shows a dialog that lets an admin transfer all personnel of [squadId] from
/// [sourceActivity] to another activity on the same date.
///
/// Returns `true` if at least one personnel was moved, `false` / `null` otherwise.
Future<bool?> showTransferSquadDialog(
  BuildContext context, {
  required GunlukFaaliyetTableData sourceActivity,
  required int squadId,
  required String squadName,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => TransferSquadDialog(
      sourceActivity: sourceActivity,
      squadId: squadId,
      squadName: squadName,
    ),
  );
}

class TransferSquadDialog extends ConsumerStatefulWidget {
  const TransferSquadDialog({
    required this.sourceActivity,
    required this.squadId,
    required this.squadName,
    super.key,
  });

  final GunlukFaaliyetTableData sourceActivity;
  final int squadId;
  final String squadName;

  @override
  ConsumerState<TransferSquadDialog> createState() =>
      _TransferSquadDialogState();
}

class _TransferSquadDialogState extends ConsumerState<TransferSquadDialog> {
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
          ? await repository.createActivityAndTransferSquad(
              sourceActivityId: widget.sourceActivity.id,
              squadId: widget.squadId,
              activityName: _newActivityNameController.text,
              actor: session,
            )
          : await repository.transferSquadBetweenActivities(
              sourceActivityId: widget.sourceActivity.id,
              targetActivityId: _selectedTargetId!,
              squadId: widget.squadId,
              actor: session,
            );
      if (!mounted) return;
      navigator.pop(result.movedCount > 0);
      if (result.movedCount > 0) {
        final skippedNote = result.skippedCount > 0
            ? l10n.transferSquadSkippedNote(result.skippedCount)
            : '';
        AppNotifications.success(
          l10n.transferSquadSuccess(
            widget.squadName,
            result.movedCount,
            skippedNote,
          ),
        );
      } else if (result.skippedCount > 0) {
        AppNotifications.info(l10n.transferSquadAllAlreadyPresent);
      }
    } catch (e) {
      if (!mounted) return;
      AppNotifications.error(l10n.transferSquadError('$e'));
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
                Icons.swap_horiz_rounded,
                color: context.accentOrOlive,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.transferSquadTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      widget.squadName,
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
            targetKeyPrefix: 'transfer-target',
            createButtonKey: const Key('squad-transfer-create-activity'),
            newNameFieldKey: const Key('squad-transfer-new-activity-name'),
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
              key: const Key('transfer-squad-confirm'),
              icon: _isTransferring
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.swap_horiz_rounded, size: 18),
              label: Text(l10n.transferSquadButton),
              onPressed: canSubmit ? () => _submit(session) : null,
            ),
          ],
        ),
      ),
    );
  }
}
