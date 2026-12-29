part of 'activity_form_screen.dart';

extension _ActivityFormActions on _ActivityFormScreenState {
  Future<void> _submitActivity() async {
    if (_preparingTaskTeams) return;
    final dateStr = DateFormat('yyyy-MM-dd').format(_draft.selectedDate);
    final name = _draft.activityName.trim();
    final userSession = ref.read(userSessionProvider);
    if (userSession == null) {
      AppNotifications.error(context.l10n.authSessionFailed);
      return;
    }

    if (name.isEmpty) {
      _updateState(() => _showNameError = true);
      return;
    }

    var payload = _draft.resolvedDuties.entries.map((
      e,
    ) {
      final note = _draft.notes[e.key]?.trim();
      return PersonnelAssignmentInput(
        personnelId: e.key,
        duty: e.value,
        note: (note != null && note.isNotEmpty) ? note : null,
      );
    }).toList();

    if (payload.isEmpty) {
      AppNotifications.warning(
        context.l10n.activityFormSelectAtLeastOneDuty,
      );
      return;
    }

    final repo = ref.read(activityRepositoryProvider);
    _preparingTaskTeams = true;
    try {
      final confirmed = await confirmTaskTeams(
          context: context,
          repository: repo,
          date: dateStr,
          assignments: payload,
          actor: userSession);
      if (confirmed == null || !mounted) return;
      payload = confirmed;
      final preview = await repo.previewActivityAssignments(
        tarih: dateStr,
        personnelAssignments: payload,
        actor: userSession,
      );
      if (!mounted) return;
      final saved = await AppNavigator.toActivityAssignmentPreview(
        context,
        args: ActivityAssignmentPreviewArgs(
          activityName: name,
          date: _draft.selectedDate,
          preview: preview,
          requiresAdminApproval: !userSession.isAdmin,
          isActive: () => mounted,
          onConfirm: () => _persistActivity(
            name: name,
            dateStr: dateStr,
            payload: payload,
            userSession: userSession,
          ),
        ),
      );
      if (saved == true && mounted) {
        _updateState(() => _allowPop = true);
        AppNavigator.popOrDashboard<void>(context);
      }
    } catch (error) {
      if (!mounted) return;
      AppNotifications.error(
        context.l10n.activityFormPreviewPrepareError(error.toString()),
      );
    } finally {
      _preparingTaskTeams = false;
    }
  }

  Future<bool> _persistActivity({
    required String name,
    required String dateStr,
    required List<PersonnelAssignmentInput> payload,
    required UserSessionState userSession,
  }) async {
    final repo = ref.read(activityRepositoryProvider);
    final isCommander = !userSession.isAdmin;
    final matches = await repo.findMatchingActivities(
      faaliyetAdi: name,
      tarih: dateStr,
      personnelAssignments: payload,
    );
    if (!mounted) return false;

    ActivityMergeResult? mergeResult;
    if (matches.isNotEmpty) {
      final choice = await ExistingActivityDialog.show(context, matches);
      if (choice == null || !mounted) return false;
      if (choice.action == ExistingActivityAction.merge) {
        mergeResult = await repo.mergeAssignmentsIntoActivity(
          expectedDate: dateStr,
          activityId: choice.activityId!,
          personnelAssignments: payload,
          updateDifferentAssignments: choice.updateDifferentAssignments,
          actor: userSession,
        );
      } else {
        await repo.createActivityWithAssignments(
          faaliyetAdi: name,
          tarih: dateStr,
          olusturanKullanici: userSession.username,
          personnelAssignments: payload,
          actor: userSession,
        );
      }
    } else {
      await repo.createActivityWithAssignments(
        faaliyetAdi: name,
        tarih: dateStr,
        olusturanKullanici: userSession.username,
        personnelAssignments: payload,
        actor: userSession,
      );
    }

    if (mounted) {
      final msg = mergeResult != null
          ? context.l10n.activityFormMergeDetailedSummary(
              mergeResult.addedCount,
              mergeResult.updatedCount,
              mergeResult.skippedCount,
            )
          : isCommander
              ? context.l10n.activityFormSavedAdminPending
              : context.l10n.activityFormSavedConflictChecked;
      AppNotifications.approvalResult(
        msg,
        pendingApproval: isCommander,
      );
      return true;
    }
    return false;
  }

  Future<void> _pickDate() async {
    final firstDate = DateTime(2020);
    final lastDate = DateTime(2100);
    final current = _draft.selectedDate;
    final initialDate = current.isBefore(firstDate)
        ? firstDate
        : current.isAfter(lastDate)
            ? lastDate
            : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      _updateState(() => _draft.setDate(picked));
    }
  }

  Future<void> _showBulkImportSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.activityFormBulkImportTitle,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.activityFormBulkImportSubtitle,
                style: context.textStyleSecondary,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  icon: const Icon(Icons.content_paste_go_rounded),
                  label: Text(context.l10n.activityFormBulkImportPasteAction),
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    final db = ref.read(databaseProvider);
                    final activityRepo = ref.read(activityRepositoryProvider);
                    final result = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => BulkImportDialog(
                        database: db,
                        activityRepository: activityRepo,
                      ),
                    );
                    if (result == true && mounted) {
                      ref.invalidate(activityRepositoryProvider);
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
