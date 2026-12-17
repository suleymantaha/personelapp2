part of 'activity_repository.dart';

extension ActivityRepositoryAssignmentOperations on ActivityRepository {
  Future<int> updateAssignmentDetails({
    required int assignmentId,
    required String gorevVeyaIzin,
    required String newStatus,
    String? aciklama,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      final assignment = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((table) => table.id.equals(assignmentId)))
          .getSingle();
      final activity = await (db.select(db.gunlukFaaliyetTable)
            ..where(
              (table) => table.id.equals(assignment.faaliyetId),
            ))
          .getSingle();
      if (newStatus != AssignmentStatus.reddedildi) {
        final status = ConflictChecker.evaluateAssignmentStatus(
          personelId: assignment.personelId,
          targetDate: activity.tarih,
          targetDuty: gorevVeyaIzin,
          reports: await _loadDomainReports(),
          existingAssignments: await _loadExistingAssignments(),
          excludeAssignmentId: assignmentId,
        );
        if (status == AssignmentStatus.beklemede) {
          throw AssignmentConflictException(
            'Assignment conflict: personnel has an existing record on ${activity.tarih}.',
            code: 'has_record',
            date: activity.tarih,
            personnelId: assignment.personelId,
          );
        }
      }
      return (db.update(db.faaliyetPersonelAtamaTable)
            ..where((tbl) => tbl.id.equals(assignmentId)))
          .write(
        FaaliyetPersonelAtamaTableCompanion(
          gorevVeyaIzin: Value(gorevVeyaIzin),
          aciklama: Value(aciklama),
          durum: Value(newStatus),
        ),
      );
    });
  }

  /// Changes the duty for personnel already assigned to [activityId].
  ///
  /// Validates the whole selection before writing anything, so a conflict or
  /// stale selection cannot leave half of a bulk edit applied. Existing notes,
  /// personnel IDs, historical team names and assignment IDs stay untouched.
  Future<int> updateExistingAssignmentDuties({
    required int activityId,
    required Iterable<int> assignmentIds,
    required String duty,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    final ids = assignmentIds.toSet();
    final normalizedDuty = duty.trim();
    if (!DutyOrLeaveType.dutiesForRole(isAdmin: true)
        .contains(normalizedDuty)) {
      throw ArgumentError.value(duty, 'duty', 'Unsupported duty');
    }
    if (ids.isEmpty) return Future.value(0);

    return db.transaction(() async {
      await requireOutputAuthority(actor);
      final activity = await (db.select(db.gunlukFaaliyetTable)
            ..where((t) => t.id.equals(activityId)))
          .getSingleOrNull();
      if (activity == null) {
        throw ArgumentError.value(
            activityId, 'activityId', 'Activity not found');
      }
      final selected = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((t) => t.id.isIn(ids)))
          .get();
      if (selected.length != ids.length ||
          selected.any((row) => row.faaliyetId != activityId)) {
        throw StateError('Selected assignments changed; reload the archive.');
      }

      final toUpdate =
          selected.where((row) => row.gorevVeyaIzin != normalizedDuty).toList();
      if (toUpdate.isEmpty) return 0;

      final reports = await _loadDomainReports();
      final existing = await _loadExistingAssignments();
      for (final row in toUpdate) {
        final status = ConflictChecker.evaluateAssignmentStatus(
          personelId: row.personelId,
          targetDate: activity.tarih,
          targetDuty: normalizedDuty,
          reports: reports,
          existingAssignments: existing,
          excludeAssignmentId: row.id,
        );
        if (status == AssignmentStatus.beklemede) {
          throw AssignmentConflictException(
            'Assignment conflict: personnel has another record on ${activity.tarih}.',
            code: 'has_record',
            date: activity.tarih,
            personnelId: row.personelId,
          );
        }
      }

      for (final row in toUpdate) {
        await (db.update(db.faaliyetPersonelAtamaTable)
              ..where((t) => t.id.equals(row.id)))
            .write(
          FaaliyetPersonelAtamaTableCompanion(
            gorevVeyaIzin: Value(normalizedDuty),
            durum: const Value(AssignmentStatus.onaylandi),
          ),
        );
      }
      return toUpdate.length;
    });
  }

  /// Add a single personnel assignment to an existing activity
  Future<int> addSingleAssignment({
    required int faaliyetId,
    required int personelId,
    required String gorevVeyaIzin,
    required String tarih,
    int? taskTeamId,
    bool isOutsideTeam = false,
    String? aciklama,
    required UserSessionState actor,
  }) async {
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      await _requirePersonnelScope(actor, [
        PersonnelAssignmentInput(
          personnelId: personelId,
          duty: gorevVeyaIzin,
          teamId: taskTeamId,
          isOutsideTeam: isOutsideTeam,
          note: aciklama,
        ),
      ]);
      final activity = await (db.select(db.gunlukFaaliyetTable)
            ..where((f) => f.id.equals(faaliyetId)))
          .getSingle();
      if (activity.tarih != tarih) {
        throw StateError(_l10n.activityRepoDateChangedRefreshError);
      }
      final duplicate = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where(
              (tbl) =>
                  tbl.faaliyetId.equals(faaliyetId) &
                  tbl.personelId.equals(personelId),
            ))
          .getSingleOrNull();
      if (duplicate != null &&
          duplicate.durum != AssignmentStatus.reddedildi) {
        return duplicate.id;
      }

      final reports = await _loadDomainReports();
      final existingAssignments = await _loadExistingAssignments();
      var status = ConflictChecker.evaluateAssignmentStatus(
        personelId: personelId,
        targetDate: tarih,
        targetDuty: gorevVeyaIzin,
        reports: reports,
        existingAssignments: existingAssignments,
        excludeAssignmentId: duplicate?.id,
      );
      if (status == AssignmentStatus.beklemede) {
        throw AssignmentConflictException(
          'Assignment conflict: personnel has an existing duty or record on $tarih.',
          code: 'has_duty_or_record',
          date: tarih,
          personnelId: personelId,
        );
      }
      if (!actor.isAdmin) status = AssignmentStatus.beklemede;

      final companion = await _newAssignment(
        actor: actor,
        faaliyetId: faaliyetId,
        personelId: personelId,
        gorevVeyaIzin: gorevVeyaIzin,
        taskTeamId: taskTeamId,
        isOutsideTeam: isOutsideTeam,
        durum: status,
        aciklama: Value(aciklama),
      );
      if (duplicate != null) {
        await (db.update(db.faaliyetPersonelAtamaTable)
              ..where((tbl) => tbl.id.equals(duplicate.id)))
            .write(companion);
        return duplicate.id;
      }
      return db.into(db.faaliyetPersonelAtamaTable).insert(companion);
    });
  }

  /// Adds multiple personnel to one existing activity in a single
  /// transaction. Existing members and conflicting assignments are reported
  /// separately instead of aborting the whole import.
  Future<ActivityAssignmentBatchResult> addAssignmentsToActivity({
    String? expectedDate,
    required int activityId,
    required List<PersonnelAssignmentInput> assignments,
    required UserSessionState actor,
  }) {
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      await _requirePersonnelScope(actor, assignments);
      final activity = await (db.select(db.gunlukFaaliyetTable)
            ..where((table) => table.id.equals(activityId)))
          .getSingleOrNull();
      if (activity == null) {
        throw ArgumentError.value(
          activityId,
          'activityId',
          'Activity not found',
        );
      }

      if (expectedDate != null && activity.tarih != expectedDate) {
        throw StateError(_l10n.activityRepoDateChangedReconfirmTeamError);
      }

      final existingInActivity = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((table) => table.faaliyetId.equals(activityId)))
          .get();
      final existingPersonnelIds =
          existingInActivity.map((row) => row.personelId).toSet();
      final reports = await _loadDomainReports();
      final existingAssignments = await _loadExistingAssignments();
      final seenPersonnelIds = <int>{};
      final decisions = <_ImportDecision>[];
      final conflictDescriptions = <String>[];
      var addedCount = 0;
      var alreadyAssignedCount = 0;
      var conflictSkippedCount = 0;

      for (final assignment in assignments) {
        final duty = assignment.duty.trim();
        if (duty.isEmpty) continue;
        if (existingPersonnelIds.contains(assignment.personnelId)) {
          alreadyAssignedCount++;
          decisions.add((
            assignment: assignment,
            status: ActivityImportStatus.alreadyAssigned
          ));
          continue;
        }
        if (!seenPersonnelIds.add(assignment.personnelId)) continue;

        var status = ConflictChecker.evaluateAssignmentStatus(
          personelId: assignment.personnelId,
          targetDate: activity.tarih,
          targetDuty: duty,
          reports: reports,
          existingAssignments: existingAssignments,
        );
        if (status == AssignmentStatus.beklemede) {
          conflictSkippedCount++;
          decisions.add(
              (assignment: assignment, status: ActivityImportStatus.conflict));
          conflictDescriptions.add(
            _l10n.activityRepoOtherRecordOnDate(
              assignment.personnelId,
              activity.tarih,
            ),
          );
          continue;
        }
        if (!actor.isAdmin) status = AssignmentStatus.beklemede;

        final id = await db.into(db.faaliyetPersonelAtamaTable).insert(
              await _newAssignment(
                actor: actor,
                faaliyetId: activityId,
                personelId: assignment.personnelId,
                gorevVeyaIzin: duty,
                durum: status,
                aciklama: Value(assignment.note?.trim()),
                taskTeamId: assignment.teamId,
                isOutsideTeam: assignment.isOutsideTeam,
              ),
            );
        existingAssignments.add(
          ExistingDutyAssignment(
            id: id,
            faaliyetId: activityId,
            personelId: assignment.personnelId,
            tarih: activity.tarih,
            gorevVeyaIzin: duty,
            durum: status,
          ),
        );
        existingPersonnelIds.add(assignment.personnelId);
        addedCount++;
        decisions
            .add((assignment: assignment, status: ActivityImportStatus.added));
      }

      return ActivityAssignmentBatchResult(
        addedCount: addedCount,
        alreadyAssignedCount: alreadyAssignedCount,
        conflictSkippedCount: conflictSkippedCount,
        conflictDescriptions: conflictDescriptions,
        outcomes: await _buildImportOutcomes(
          activityName: activity.faaliyetAdi,
          date: activity.tarih,
          decisions: decisions,
          targetActivityId: activityId,
        ),
      );
    });
  }

  /// Transfer all assignments belonging to a squad (timId) from one activity
  /// to another within the same day in a single atomic transaction.
  ///
  /// For each personnel in [squadId]:
  ///   1. Remove their assignment from [sourceActivityId].
  ///   2. Re-evaluate conflict status against the [targetActivityId]'s date.
  ///   3. Insert into [targetActivityId] with the new status.
  ///
  /// Returns a [SquadTransferResult] containing counts and any skipped personnel.
}
