part of 'activity_repository.dart';

extension ActivityRepositoryQueryOperations on ActivityRepository {
  Future<int> renameActivity({
    required int activityId,
    required String newName,
    required UserSessionState actor,
  }) {
    _requireAdmin(actor);
    final normalizedName = newName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(
          newName, 'newName', _l10n.activityRepoNameEmptyError);
    }
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      return (db.update(db.gunlukFaaliyetTable)
            ..where(
              (table) => table.id.equals(activityId),
            ))
          .write(
              GunlukFaaliyetTableCompanion(faaliyetAdi: Value(normalizedName)));
    });
  }

  Stream<List<GunlukFaaliyetTableData>> watchAllActivities({
    int? limit,
    int offset = 0,
    String? startDate,
    String? endDate,
  }) {
    final query = db.select(db.gunlukFaaliyetTable);
    if (startDate != null) {
      query.where((tbl) => tbl.tarih.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where((tbl) => tbl.tarih.isSmallerOrEqualValue(endDate));
    }
    query.orderBy([
      (tbl) => OrderingTerm(expression: tbl.id, mode: OrderingMode.desc),
    ]);
    if (limit != null || offset > 0) {
      query.limit(limit ?? -1, offset: offset);
    }
    return query.watch();
  }

  @Deprecated(
    'Aynı tarihte birden fazla faaliyet desteklenir. '
    'Tarih bazlı birleştirme veri kaybına yol açar.',
  )
  Future<void> consolidateDuplicateActivities() async {
    // Intentionally left as a safe no-op for legacy callers.
  }

  /// Watch pending duty assignments
  Stream<List<FaaliyetPersonelAtamaTableData>> watchPendingAssignments() {
    return (db.select(db.faaliyetPersonelAtamaTable)
          ..where((tbl) => tbl.durum.equals(AssignmentStatus.beklemede)))
        .watch();
  }

  /// Fetch all activity cards on a specific date (`yyyy-MM-dd`).
  Future<List<GunlukFaaliyetTableData>> getActivitiesByDate(String dateStr) {
    return (db.select(db.gunlukFaaliyetTable)
          ..where((tbl) => tbl.tarih.equals(dateStr))
          ..orderBy([
            (tbl) => OrderingTerm(expression: tbl.id, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Count remaining assignments attached to an activity card.
  Future<int> countAssignmentsForActivity(int activityId) async {
    final rows = await (db.select(db.faaliyetPersonelAtamaTable)
          ..where((tbl) => tbl.faaliyetId.equals(activityId)))
        .get();
    return rows.length;
  }

  /// Watch all duty assignments for a given date
  Stream<List<FaaliyetPersonelAtamaTableData>> watchAssignmentsByDate(
    String dateStr,
  ) {
    final query = db.select(db.faaliyetPersonelAtamaTable).join([
      innerJoin(
        db.gunlukFaaliyetTable,
        db.gunlukFaaliyetTable.id.equalsExp(
          db.faaliyetPersonelAtamaTable.faaliyetId,
        ),
      ),
    ])
      ..where(db.gunlukFaaliyetTable.tarih.equals(dateStr));

    return query.watch().map(
          (rows) => rows
              .map((row) => row.readTable(db.faaliyetPersonelAtamaTable))
              .toList(),
        );
  }

  /// Watch all activities for a specific team/squad
  Stream<List<GunlukFaaliyetTableData>> watchActivitiesForTeam(int timId) {
    final query = db.select(db.gunlukFaaliyetTable).join([
      innerJoin(
        db.faaliyetPersonelAtamaTable,
        db.faaliyetPersonelAtamaTable.faaliyetId.equalsExp(
          db.gunlukFaaliyetTable.id,
        ),
      ),
      innerJoin(
        db.personelTable,
        db.personelTable.id.equalsExp(db.faaliyetPersonelAtamaTable.personelId),
      ),
    ])
      ..where(db.faaliyetPersonelAtamaTable.gorevTimId.equals(timId));

    return query.watch().map((rows) {
      final map = <int, GunlukFaaliyetTableData>{};
      for (final row in rows) {
        final act = row.readTable(db.gunlukFaaliyetTable);
        map[act.id] = act;
      }
      return map.values.toList();
    });
  }

  Stream<List<GunlukFaaliyetTableData>> watchActivitiesForCommander(
      String username) {
    final otherTeams = db.alias(db.timTable, 'other_commander_teams');
    final hasNoOtherOwnedTeam = notExistsQuery(db.select(otherTeams)
      ..where((team) =>
          team.timKomutaniId.equalsExp(db.kullaniciTable.id) &
          team.id.equalsExp(db.timTable.id).not()));
    final query = db.select(db.gunlukFaaliyetTable).join([
      innerJoin(
          db.faaliyetPersonelAtamaTable,
          db.faaliyetPersonelAtamaTable.faaliyetId
              .equalsExp(db.gunlukFaaliyetTable.id)),
      innerJoin(db.timTable,
          db.timTable.id.equalsExp(db.faaliyetPersonelAtamaTable.gorevTimId)),
      innerJoin(
          db.kullaniciTable,
          db.kullaniciTable.id.equalsExp(db.timTable.timKomutaniId) &
              (db.kullaniciTable.timId.equalsExp(db.timTable.id) |
                  (db.kullaniciTable.timId.isNull() & hasNoOtherOwnedTeam))),
    ])
      ..where(db.kullaniciTable.kullaniciAdi.equals(username) &
          db.kullaniciTable.rol.equals('tim_komutani'));
    return query.watch().map((rows) {
      final activities = <int, GunlukFaaliyetTableData>{};
      for (final row in rows) {
        final activity = row.readTable(db.gunlukFaaliyetTable);
        activities[activity.id] = activity;
      }
      return activities.values.toList();
    });
  }

  /// Save daily activity and perform smart conflict evaluation for each assigned personnel
  Future<int> createActivityWithAssignments({
    required String faaliyetAdi,
    required String tarih,
    required String olusturanKullanici,
    required List<PersonnelAssignmentInput> personnelAssignments,
    required UserSessionState actor,
  }) {
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      await _requirePersonnelScope(actor, personnelAssignments);
      return _createActivityWithinTransaction(
        ActivityCreateRequest(
          faaliyetAdi: faaliyetAdi,
          tarih: tarih,
          olusturanKullanici: olusturanKullanici,
          personnelAssignments: personnelAssignments,
        ),
        requiresApproval: !actor.isAdmin,
        actor: actor,
      );
    });
  }

  Future<ActivityAssignmentPreview> previewActivityAssignments({
    required String tarih,
    required List<PersonnelAssignmentInput> personnelAssignments,
    required UserSessionState actor,
  }) async {
    await _requirePersonnelScope(actor, personnelAssignments);
    final reports = await _loadDomainReports();
    final existingAssignments = await _loadExistingAssignments();
    final personnelIds = personnelAssignments
        .map((assignment) => assignment.personnelId)
        .toSet();
    final personnel = personnelIds.isEmpty
        ? <PersonelTableData>[]
        : await (db.select(db.personelTable)
              ..where((table) => table.id.isIn(personnelIds)))
            .get();
    final personnelById = {for (final person in personnel) person.id: person};
    final squads = await db.select(db.timTable).get();
    final seen = <int>{};
    final items = <ActivityAssignmentPreviewItem>[];

    for (final assignment in personnelAssignments) {
      final duty = assignment.duty.trim();
      if (duty.isEmpty || !seen.add(assignment.personnelId)) continue;
      final person = personnelById[assignment.personnelId];
      if (person == null) continue;
      final evaluatedStatus = ConflictChecker.evaluateAssignmentStatus(
        personelId: person.id,
        targetDate: tarih,
        targetDuty: duty,
        reports: reports,
        existingAssignments: existingAssignments,
      );
      final hasConflict = evaluatedStatus == AssignmentStatus.beklemede;
      final team = await resolveAssignmentTeam(
          assignment: assignment, date: tarih, actor: actor);
      items.add(
        ActivityAssignmentPreviewItem(
          personnelId: person.id,
          name: person.adSoyad,
          rank: person.rutbe,
          squadId: team.teamId,
          duty: duty,
          note: assignment.note,
          expectedStatus: hasConflict || !actor.isAdmin
              ? AssignmentStatus.beklemede
              : AssignmentStatus.onaylandi,
          hasConflict: hasConflict,
        ),
      );
    }

    return ActivityAssignmentPreview(
      items: items,
      squadNames: {for (final squad in squads) squad.id: squad.timAdi},
    );
  }

  Future<List<ExistingActivityMatch>> findMatchingActivities({
    required String faaliyetAdi,
    required String tarih,
    required List<PersonnelAssignmentInput> personnelAssignments,
  }) async {
    final activities = await (db.select(db.gunlukFaaliyetTable)
          ..where((table) => table.tarih.equals(tarih)))
        .get();
    final normalizedName = _normalizeActivityName(faaliyetAdi);
    final matches = activities
        .where(
          (activity) =>
              _normalizeActivityName(activity.faaliyetAdi) == normalizedName,
        )
        .toList();
    if (matches.isEmpty) return const [];
    final assignments = await (db.select(db.faaliyetPersonelAtamaTable)
          ..where(
            (table) => table.faaliyetId.isIn(matches.map((item) => item.id)),
          ))
        .get();
    final assignmentsByActivity = <int, List<FaaliyetPersonelAtamaTableData>>{};
    for (final assignment in assignments) {
      assignmentsByActivity
          .putIfAbsent(assignment.faaliyetId, () => [])
          .add(assignment);
    }
    final result = <ExistingActivityMatch>[];
    for (final activity in matches) {
      final existing = assignmentsByActivity[activity.id] ??
          const <FaaliyetPersonelAtamaTableData>[];
      final byPersonnel = {
        for (final assignment in existing) assignment.personelId: assignment,
      };
      var newCount = 0;
      var unchangedCount = 0;
      var differentCount = 0;
      final seen = <int>{};
      for (final item in personnelAssignments) {
        final personId = item.personnelId;
        if (!seen.add(personId)) continue;
        final current = byPersonnel[personId];
        if (current == null) {
          newCount++;
        } else if (current.gorevVeyaIzin.trim() == item.duty.trim() &&
            _normalizeNote(current.aciklama) == _normalizeNote(item.note)) {
          unchangedCount++;
        } else {
          differentCount++;
        }
      }
      result.add(
        ExistingActivityMatch(
          activity: activity,
          newPersonnelCount: newCount,
          unchangedPersonnelCount: unchangedCount,
          differentPersonnelCount: differentCount,
        ),
      );
    }
    result.sort((a, b) => b.activity.id.compareTo(a.activity.id));
    return result;
  }

  Future<ActivityMergeResult> mergeAssignmentsIntoActivity({
    String? expectedDate,
    required int activityId,
    required List<PersonnelAssignmentInput> personnelAssignments,
    required bool updateDifferentAssignments,
    required UserSessionState actor,
  }) {
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      await _requirePersonnelScope(actor, personnelAssignments);
      final activity = await (db.select(db.gunlukFaaliyetTable)
            ..where((table) => table.id.equals(activityId)))
          .getSingle();
      if (expectedDate != null && activity.tarih != expectedDate) {
        throw StateError(_l10n.activityRepoDateChangedReconfirmTeamError);
      }
      final existingRows = await (db.select(db.faaliyetPersonelAtamaTable)
            ..where((table) => table.faaliyetId.equals(activityId)))
          .get();
      final byPersonnel = {
        for (final assignment in existingRows)
          assignment.personelId: assignment,
      };
      final reports = await _loadDomainReports();
      final allAssignments = await _loadExistingAssignments();
      var addedCount = 0;
      var updatedCount = 0;
      var unchangedCount = 0;
      var conflictSkippedCount = 0;
      final skippedPersonnelIds = <int>[];
      final seen = <int>{};

      for (final item in personnelAssignments) {
        final personId = item.personnelId;
        final duty = item.duty.trim();
        if (duty.isEmpty || !seen.add(personId)) continue;
        final note = _normalizeNote(item.note);
        final current = byPersonnel[personId];
        if (current != null) {
          final isSame = current.durum != AssignmentStatus.reddedildi &&
              current.gorevVeyaIzin.trim() == duty &&
              _normalizeNote(current.aciklama) == note;
          if (isSame) { unchangedCount++; continue; }
          if (!updateDifferentAssignments && current.durum != AssignmentStatus.reddedildi) {
            conflictSkippedCount++; skippedPersonnelIds.add(personId); continue;
          }
          var status = ConflictChecker.evaluateAssignmentStatus(
            personelId: personId, targetDate: activity.tarih, targetDuty: duty,
            reports: reports, existingAssignments: allAssignments, excludeAssignmentId: current.id,
          );
          if (status == AssignmentStatus.beklemede) {
            conflictSkippedCount++; skippedPersonnelIds.add(personId); continue;
          }
          if (!actor.isAdmin) status = AssignmentStatus.beklemede;
          final companion = (item.teamId != null || item.isOutsideTeam)
              ? await _newAssignment(
                  actor: actor, faaliyetId: activityId, personelId: personId,
                  gorevVeyaIzin: duty, taskTeamId: item.teamId,
                  isOutsideTeam: item.isOutsideTeam, durum: status,
                  aciklama: Value(note.isEmpty ? null : note),
                )
              : FaaliyetPersonelAtamaTableCompanion(
                  gorevVeyaIzin: Value(duty),
                  aciklama: Value(note.isEmpty ? null : note),
                  durum: Value(status),
                );
          await (db.update(db.faaliyetPersonelAtamaTable)
                ..where((table) => table.id.equals(current.id)))
              .write(companion);
          updatedCount++;
          continue;
        }

        var status = ConflictChecker.evaluateAssignmentStatus(
          personelId: personId,
          targetDate: activity.tarih,
          targetDuty: duty,
          reports: reports,
          existingAssignments: allAssignments,
        );
        if (status == AssignmentStatus.beklemede) {
          conflictSkippedCount++;
          skippedPersonnelIds.add(personId);
          continue;
        }
        if (!actor.isAdmin) status = AssignmentStatus.beklemede;
        final assignmentId =
            await db.into(db.faaliyetPersonelAtamaTable).insert(
                  await _newAssignment(
                    actor: actor,
                    faaliyetId: activityId,
                    personelId: personId,
                    taskTeamId: item.teamId,
                    isOutsideTeam: item.isOutsideTeam,
                    gorevVeyaIzin: duty,
                    durum: status,
                    aciklama: Value(note.isEmpty ? null : note),
                  ),
                );
        allAssignments.add(
          ExistingDutyAssignment(
            id: assignmentId,
            faaliyetId: activityId,
            personelId: personId,
            tarih: activity.tarih,
            gorevVeyaIzin: duty,
            durum: status,
          ),
        );
        addedCount++;
      }
      return ActivityMergeResult(
        activityId: activityId,
        addedCount: addedCount,
        updatedCount: updatedCount,
        skippedCount: unchangedCount + conflictSkippedCount,
        unchangedCount: unchangedCount,
        conflictSkippedCount: conflictSkippedCount,
        skippedPersonnelIds: skippedPersonnelIds,
      );
    });
  }

  Future<ActivityBatchCreateResult> createActivitiesWithAssignments(
    List<ActivityCreateRequest> requests, {
    required UserSessionState actor,
  }) {
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      if (!actor.isAdmin) {
        throw AuthorizationException(_l10n.activityRepoBulkImportAdminOnlyError);
      }
      final ids = <int>[];
      final outcomes = <ActivityImportOutcome>[];
      final skipped = <({int personelId, String date, String activity})>[];
      var addedCount = 0;
      var alreadyAssignedCount = 0;

      for (final request in requests) {
        await _requirePersonnelScope(actor, request.personnelAssignments);
        final decisions = <_ImportDecision>[];
        final sameDayActivities = await (db.select(db.gunlukFaaliyetTable)
              ..where((tbl) => tbl.tarih.equals(request.tarih)))
            .get();
        final normalizedRequestName = _normalizeActivityName(
          request.faaliyetAdi,
        );
        final matchingActivities = sameDayActivities
            .where(
              (activity) =>
                  _normalizeActivityName(activity.faaliyetAdi) ==
                  normalizedRequestName,
            )
            .toList();
        final existingActivity =
            matchingActivities.isEmpty ? null : matchingActivities.first;

        if (existingActivity != null) {
          ids.add(existingActivity.id);
          final previous = await (db.select(db.faaliyetPersonelAtamaTable)
                ..where((t) => t.faaliyetId.equals(existingActivity.id)))
              .get();
          final mergeResult = await mergeAssignmentsIntoActivity(
            activityId: existingActivity.id,
            personnelAssignments: request.personnelAssignments,
            updateDifferentAssignments: false,
            actor: actor,
          );
          addedCount += mergeResult.addedCount;
          alreadyAssignedCount += mergeResult.unchangedCount;
          skipped.addAll(
            mergeResult.skippedPersonnelIds.map(
              (personelId) => (
                personelId: personelId,
                date: request.tarih,
                activity: request.faaliyetAdi,
              ),
            ),
          );
          final seen = <int>{};
          for (final item in request.personnelAssignments) {
            if (item.duty.trim().isEmpty || !seen.add(item.personnelId)) {
              continue;
            }
            decisions.add((
              assignment: item,
              status: mergeResult.skippedPersonnelIds.contains(item.personnelId)
                  ? ActivityImportStatus.conflict
                  : previous.any((row) => row.personelId == item.personnelId)
                      ? ActivityImportStatus.alreadyAssigned
                      : ActivityImportStatus.added,
            ));
          }
        } else {
          final activitySkipped = <int>[];
          final id = await _createActivityWithinTransaction(
            request,
            requiresApproval: false,
            actor: actor,
            skippedPersonnelIds: activitySkipped,
          );
          final inserted = await (db.select(db.faaliyetPersonelAtamaTable)
                ..where((table) => table.faaliyetId.equals(id)))
              .get();
          if (inserted.isEmpty) {
            // Only this newly created bulk-import card is eligible for cleanup.
            await (db.delete(db.gunlukFaaliyetTable)
                  ..where((t) => t.id.equals(id)))
                .go();
          } else {
            ids.add(id);
          }
          addedCount += inserted.length;
          skipped.addAll(
            activitySkipped.map(
              (personelId) => (
                personelId: personelId,
                date: request.tarih,
                activity: request.faaliyetAdi,
              ),
            ),
          );
          final seen = <int>{};
          for (final item in request.personnelAssignments) {
            if (item.duty.trim().isEmpty || !seen.add(item.personnelId)) {
              continue;
            }
            decisions.add((
              assignment: item,
              status: activitySkipped.contains(item.personnelId)
                  ? ActivityImportStatus.conflict
                  : ActivityImportStatus.added,
            ));
          }
        }
        outcomes.addAll(await _buildImportOutcomes(
          activityName: request.faaliyetAdi,
          date: request.tarih,
          decisions: decisions,
          targetActivityId: existingActivity?.id,
        ));
      }
      final personnelIds = skipped.map((item) => item.personelId).toSet();
      final personnel = personnelIds.isEmpty
          ? const <PersonelTableData>[]
          : await (db.select(db.personelTable)
                ..where((table) => table.id.isIn(personnelIds)))
              .get();
      final names = {for (final person in personnel) person.id: person.adSoyad};
      return ActivityBatchCreateResult(
        activityIds: ids,
        addedAssignmentCount: addedCount,
        alreadyAssignedCount: alreadyAssignedCount,
        skippedAssignmentCount: skipped.length,
        outcomes: outcomes,
        conflictDescriptions: [
          for (final item in skipped)
            _l10n.activityRepoBatchConflictDescription(
              names[item.personelId] ??
                  _l10n.activityDetailPersonnelFallback(item.personelId),
              item.date,
              item.activity,
            ),
        ],
      );
    });
  }
}
