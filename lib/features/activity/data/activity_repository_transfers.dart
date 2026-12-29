part of 'activity_repository.dart';

extension ActivityRepositoryTransferOperations on ActivityRepository {
  Future<SquadTransferResult> transferSquadBetweenActivities({
    required int sourceActivityId,
    required int targetActivityId,
    required int squadId,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      // Load both activities
      final sourceActivity = await (db.select(
        db.gunlukFaaliyetTable,
      )..where((tbl) => tbl.id.equals(sourceActivityId)))
          .getSingleOrNull();
      if (sourceActivity == null) {
        throw ArgumentError(
            _l10n.activityRepoSourceNotFoundError(sourceActivityId));
      }
      final targetActivity = await (db.select(
        db.gunlukFaaliyetTable,
      )..where((tbl) => tbl.id.equals(targetActivityId)))
          .getSingleOrNull();
      if (targetActivity == null) {
        throw ArgumentError(
            _l10n.activityRepoTargetNotFoundError(targetActivityId));
      }

      // Find source assignments that belong to the given squad
      final allSourceAssignments =
          await (db.select(db.faaliyetPersonelAtamaTable)
                ..where((tbl) => tbl.faaliyetId.equals(sourceActivityId)))
              .get();

      final toTransfer = allSourceAssignments
          .where((a) =>
              a.gorevTimId == squadId && a.durum != AssignmentStatus.reddedildi)
          .toList();

      if (toTransfer.isEmpty) {
        return const SquadTransferResult(
          movedCount: 0,
          skippedCount: 0,
          skippedPersonnelIds: [],
        );
      }

      // Load conflict data after removal will take place
      // We pass excludeActivityId=sourceActivityId so those assignments won't
      // block themselves in the conflict check.
      final reports = await _loadDomainReports();
      final existingAssignments = await _loadExistingAssignments();

      var movedCount = 0;
      var skippedCount = 0;
      final skippedPersonnelIds = <int>[];

      for (final assignment in toTransfer) {
        // Check if the personnel already has an assignment in the target activity
        final alreadyInTarget = await (db.select(db.faaliyetPersonelAtamaTable)
              ..where(
                (tbl) =>
                    tbl.faaliyetId.equals(targetActivityId) &
                    tbl.personelId.equals(assignment.personelId),
              ))
            .getSingleOrNull();
        if (alreadyInTarget != null) {
          // Personnel already assigned to target; skip to avoid duplicate
          skippedPersonnelIds.add(assignment.personelId);
          skippedCount++;
          continue;
        }

        // Evaluate conflict status for the target activity date,
        // excluding the current source assignment so it doesn't block itself
        final status = ConflictChecker.evaluateAssignmentStatus(
          personelId: assignment.personelId,
          targetDate: targetActivity.tarih,
          targetDuty: assignment.gorevVeyaIzin,
          reports: reports,
          existingAssignments: existingAssignments,
          excludeAssignmentId: assignment.id,
        );

        // Delete from source
        await (db.delete(db.faaliyetPersonelAtamaTable)
              ..where((tbl) => tbl.id.equals(assignment.id)))
            .go();

        // Insert into target
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              await _newAssignment(
                actor: actor,
                faaliyetId: targetActivityId,
                personelId: assignment.personelId,
                gorevVeyaIzin: assignment.gorevVeyaIzin,
                durum: status,
                aciklama: Value(assignment.aciklama),
                sourceAssignment: assignment,
              ),
            );
        movedCount++;
      }

      return SquadTransferResult(
        movedCount: movedCount,
        skippedCount: skippedCount,
        skippedPersonnelIds: skippedPersonnelIds,
      );
    });
  }

  /// Creates a new activity on the source activity's date and transfers the
  /// selected squad into it as one atomic operation.
  Future<SquadTransferResult> createActivityAndTransferSquad({
    required int sourceActivityId,
    required int squadId,
    required String activityName,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    final trimmedName = activityName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(
          activityName, 'activityName', _l10n.activityRepoCannotBeEmptyError);
    }
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      final source = await (db.select(db.gunlukFaaliyetTable)
            ..where(
              (table) => table.id.equals(sourceActivityId),
            ))
          .getSingleOrNull();
      if (source == null) {
        throw ArgumentError(
            _l10n.activityRepoSourceNotFoundError(sourceActivityId));
      }
      final targetId = await _createActivityWithinTransaction(
        ActivityCreateRequest(
          faaliyetAdi: trimmedName,
          tarih: source.tarih,
          olusturanKullanici: actor.username,
          personnelAssignments: const [],
        ),
        requiresApproval: false,
        actor: actor,
      );
      final result = await transferSquadBetweenActivities(
        sourceActivityId: sourceActivityId,
        targetActivityId: targetId,
        squadId: squadId,
        actor: actor,
      );
      if (result.movedCount == 0) {
        await (db.delete(db.gunlukFaaliyetTable)
              ..where((table) => table.id.equals(targetId)))
            .go();
      }
      return result;
    });
  }

  /// Tek bir personel atamasını (assignmentId) kaynak faaliyet kartından
  /// [targetActivityId] numaralı karta atomik olarak taşır.
  ///
  /// İşlem adımları (tek transaction):
  ///   1. [assignmentId]'yi doğrula — yoksa [ArgumentError].
  ///   2. [targetActivityId]'yi doğrula — yoksa [ArgumentError].
  ///   3. Hedefte aynı personel varsa [PersonnelTransferResult(moved: false)] döner.
  ///   4. Çakışma kontrolü (ConflictChecker) — kaynak atamanın ID'si hariç tutulur.
  ///   5. Kaynak atamayı siler, hedef karta yeni durum ile ekler.
  Future<PersonnelTransferResult> transferPersonnelBetweenActivities({
    required int assignmentId,
    required int targetActivityId,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      // 1. Kaynak atamayı yükle
      final assignment = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((tbl) => tbl.id.equals(assignmentId)))
          .getSingleOrNull();
      if (assignment == null) {
        throw ArgumentError(
            _l10n.activityRepoAssignmentNotFoundError(assignmentId));
      }

      // 2. Hedef faaliyeti yükle
      final target = await (db.select(
        db.gunlukFaaliyetTable,
      )..where((tbl) => tbl.id.equals(targetActivityId)))
          .getSingleOrNull();
      if (target == null) {
        throw ArgumentError(
            _l10n.activityRepoTargetNotFoundError(targetActivityId));
      }

      // 3. Hedefte zaten var mı?
      final alreadyInTarget = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where(
              (tbl) =>
                  tbl.faaliyetId.equals(targetActivityId) &
                  tbl.personelId.equals(assignment.personelId),
            ))
          .getSingleOrNull();
      if (alreadyInTarget != null) {
        return PersonnelTransferResult(
          moved: false,
          reasonCode: 'already_in_target',
          reason: _l10n.transferPersonnelAlreadyInTarget,
        );
      }

      // 4. Çakışma kontrolü (kaynak atama ID'si dışlanır → kendini bloklamamak için)
      final status = assignment.durum == AssignmentStatus.reddedildi
          ? AssignmentStatus.reddedildi
          : ConflictChecker.evaluateAssignmentStatus(
              personelId: assignment.personelId,
              targetDate: target.tarih,
              targetDuty: assignment.gorevVeyaIzin,
              reports: await _loadDomainReports(),
              existingAssignments: await _loadExistingAssignments(),
              excludeAssignmentId: assignment.id,
            );

      // 5. Sil & ekle
      await (db.delete(db.faaliyetPersonelAtamaTable)
            ..where((tbl) => tbl.id.equals(assignment.id)))
          .go();

      await db.into(db.faaliyetPersonelAtamaTable).insert(
            await _newAssignment(
              actor: actor,
              faaliyetId: targetActivityId,
              personelId: assignment.personelId,
              gorevVeyaIzin: assignment.gorevVeyaIzin,
              durum: status,
              aciklama: Value(assignment.aciklama),
              sourceAssignment: assignment,
            ),
          );

      return const PersonnelTransferResult(moved: true);
    });
  }

  /// Creates a new activity on the source assignment's date and transfers the
  /// selected personnel into it as one atomic operation.
  Future<PersonnelTransferResult> createActivityAndTransferPersonnel({
    required int assignmentId,
    required String activityName,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    final trimmedName = activityName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(
          activityName, 'activityName', _l10n.activityRepoCannotBeEmptyError);
    }
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      final assignment = await (db.select(
        db.faaliyetPersonelAtamaTable,
      )..where((table) => table.id.equals(assignmentId)))
          .getSingleOrNull();
      if (assignment == null) {
        throw ArgumentError(
            _l10n.activityRepoAssignmentNotFoundError(assignmentId));
      }
      final source = await (db.select(db.gunlukFaaliyetTable)
            ..where(
              (table) => table.id.equals(assignment.faaliyetId),
            ))
          .getSingleOrNull();
      if (source == null) {
        throw ArgumentError(
          _l10n.activityRepoSourceNotFoundError(assignment.faaliyetId),
        );
      }
      final targetId = await _createActivityWithinTransaction(
        ActivityCreateRequest(
          faaliyetAdi: trimmedName,
          tarih: source.tarih,
          olusturanKullanici: actor.username,
          personnelAssignments: const [],
        ),
        requiresApproval: false,
        actor: actor,
      );
      return transferPersonnelBetweenActivities(
        assignmentId: assignmentId,
        targetActivityId: targetId,
        actor: actor,
      );
    });
  }

  /// Save medical report
  Future<int> addMedicalReport({
    required int personelId,
    required String raporBaslangic,
    required String raporBitis,
    String? aciklama,
  }) {
    if (!_isValidIsoDate(raporBaslangic) || !_isValidIsoDate(raporBitis) || raporBaslangic.compareTo(raporBitis) > 0) {
      throw ArgumentError('Invalid report date range: $raporBaslangic..$raporBitis');
    }
    return db.transaction(() async {
      final reports = await _loadDomainReports();
      final assignments = await _loadExistingAssignments();
      var day = DateTime.parse(raporBaslangic);
      final lastDay = DateTime.parse(raporBitis);
      while (!day.isAfter(lastDay)) {
        final date = '${day.year.toString().padLeft(4, '0')}-'
            '${day.month.toString().padLeft(2, '0')}-'
            '${day.day.toString().padLeft(2, '0')}';
        final status = ConflictChecker.evaluateAssignmentStatus(
          personelId: personelId,
          targetDate: date,
          targetDuty: DutyOrLeaveType.raporlu,
          reports: reports,
          existingAssignments: assignments,
        );
        if (status == AssignmentStatus.beklemede) {
          throw AssignmentConflictException(
            'Assignment conflict: personnel has an existing duty, leave, or report on $date. Report was not saved.',
            code: 'report_conflict',
            date: date,
            personnelId: personelId,
          );
        }
        day = DateTime(day.year, day.month, day.day + 1);
      }
      return db.into(db.raporKayitTable).insert(
            RaporKayitTableCompanion.insert(
              personelId: personelId,
              raporBaslangic: raporBaslangic,
              raporBitis: raporBitis,
              aciklama: Value(aciklama),
            ),
          );
    });
  }

  /// Atomically assigns or moves a single personnel record on [targetDate]
  /// from the monthly matrix. Never creates an empty activity card or deletes
  /// [moveFromAssignmentId] when a duty/report conflict exists.
  Future<({int activityId, int assignmentId, int? emptiedSourceActivityId})>
      assignOrMoveOnMatrixDate({
    required int personelId,
    required String targetDate,
    required String duty,
    required UserSessionState actor,
    int? existingActivityId,
    String? newActivityName,
    String? note,
    int? taskTeamId,
    bool isOutsideTeam = false,
    bool preferExistingSingleCard = false,
    int? moveFromAssignmentId,
  }) {
    final normalizedDuty = duty.trim();
    if (normalizedDuty.isEmpty) {
      throw ArgumentError.value(duty, 'duty', _l10n.activityRepoDutyEmptyError);
    }
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      FaaliyetPersonelAtamaTableData? sourceAssignment;
      if (moveFromAssignmentId != null) {
        _requireAdmin(actor);
        sourceAssignment = await (db.select(db.faaliyetPersonelAtamaTable)
              ..where((t) => t.id.equals(moveFromAssignmentId)))
            .getSingleOrNull();
        if (sourceAssignment == null) {
          throw ArgumentError(
              _l10n.activityRepoSourceAssignmentNotFoundError(
                  moveFromAssignmentId));
        }
        if (sourceAssignment.personelId != personelId) {
          throw ArgumentError(
              _l10n.activityRepoSourceAssignmentPersonMismatchError);
        }
      }

      int? resolvedTeamId = taskTeamId;
      var resolvedOutsideTeam = isOutsideTeam;
      if (taskTeamId == null && !isOutsideTeam) {
        try {
          final resolved = await resolveAssignmentTeam(
            assignment: PersonnelAssignmentInput(personnelId: personelId, duty: normalizedDuty, note: note),
            date: targetDate,
            actor: actor,
          );
          resolvedTeamId = resolved.teamId;
          resolvedOutsideTeam = resolved.teamId == null;
        } on TaskTeamRequiredException {
          if (!actor.isAdmin) rethrow;
          final dbPerson = await (db.select(db.personelTable)..where((p) => p.id.equals(personelId))).getSingle();
          await _requirePersonnelScope(actor, [
            PersonnelAssignmentInput(
              personnelId: personelId, duty: normalizedDuty,
              teamId: dbPerson.timId, isOutsideTeam: dbPerson.timId == null, note: note,
            ),
          ]);
          resolvedTeamId = dbPerson.timId;
          resolvedOutsideTeam = dbPerson.timId == null;
        }
      }

      final reports = await _loadDomainReports();
      final existingAssignments = await _loadExistingAssignments();
      final conflictStatus = ConflictChecker.evaluateAssignmentStatus(
        personelId: personelId,
        targetDate: targetDate,
        targetDuty: normalizedDuty,
        reports: reports,
        existingAssignments: existingAssignments,
        excludeAssignmentId: moveFromAssignmentId,
      );
      if (conflictStatus == AssignmentStatus.beklemede) {
        throw AssignmentConflictException(
          'Assignment conflict on $targetDate.',
          code: 'has_duty_or_record',
          date: targetDate,
          personnelId: personelId,
        );
      }

      var targetActivityId = existingActivityId;
      if (targetActivityId != null) {
        final targetAct = await (db.select(db.gunlukFaaliyetTable)
              ..where((t) => t.id.equals(targetActivityId!)))
            .getSingleOrNull();
        if (targetAct == null) {
          throw ArgumentError(
              _l10n.activityRepoTargetNotFoundError(targetActivityId));
        }
        if (targetAct.tarih != targetDate) {
          throw StateError(_l10n.activityRepoDateChangedRefreshError);
        }
      } else {
        final dayActivities = await getActivitiesByDate(targetDate);
        final trimmedName = newActivityName?.trim() ?? '';
        if (trimmedName.isNotEmpty) {
          final normalizedTarget = _normalizeActivityName(trimmedName);
          for (final act in dayActivities) {
            if (_normalizeActivityName(act.faaliyetAdi) == normalizedTarget) {
              targetActivityId = act.id;
              break;
            }
          }
        } else if (preferExistingSingleCard && dayActivities.length == 1) {
          targetActivityId = dayActivities.first.id;
        }

        targetActivityId ??= await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: trimmedName.isEmpty
                    ? TurkishStringNormalizer.toUpperTr(normalizedDuty)
                    : trimmedName,
                tarih: targetDate,
                olusturanKullanici: actor.username,
                olusturmaTarihi: DateTime.now().toIso8601String(),
              ),
            );
      }

      int? emptiedSourceActivityId;
      if (sourceAssignment != null) {
        await (db.delete(db.faaliyetPersonelAtamaTable)
              ..where((t) => t.id.equals(sourceAssignment!.id)))
            .go();
        if (sourceAssignment.faaliyetId != targetActivityId &&
            await countAssignmentsForActivity(sourceAssignment.faaliyetId) ==
                0) {
          emptiedSourceActivityId = sourceAssignment.faaliyetId;
        }
      }

      final duplicate = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where(
              (t) =>
                  t.faaliyetId.equals(targetActivityId!) &
                  t.personelId.equals(personelId),
            ))
          .getSingleOrNull();
      if (duplicate != null) {
        throw AssignmentConflictException(
          'Personnel already assigned to target activity.',
          code: 'already_assigned',
          date: targetDate,
          personnelId: personelId,
        );
      }

      final finalStatus = actor.isAdmin
          ? AssignmentStatus.onaylandi
          : AssignmentStatus.beklemede;
      final insertedId = await db.into(db.faaliyetPersonelAtamaTable).insert(
            await _newAssignment(
              actor: actor,
              faaliyetId: targetActivityId,
              personelId: personelId,
              gorevVeyaIzin: normalizedDuty,
              durum: finalStatus,
              aciklama: Value(note),
              taskTeamId: resolvedTeamId,
              isOutsideTeam: resolvedOutsideTeam,
            ),
          );

      return (
        activityId: targetActivityId,
        assignmentId: insertedId,
        emptiedSourceActivityId: emptiedSourceActivityId,
      );
    });
  }
}
