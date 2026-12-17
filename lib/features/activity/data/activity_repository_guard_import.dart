part of 'activity_repository.dart';

typedef GuardImportRow = ({
  String date,
  int person,
  String name,
  String rank,
  String duty,
  int? source,
  int sourceCardId,
  int? target,
  bool movable,
});

class GuardImportChanged implements Exception {}

extension GuardImportRepository on ActivityRepository {
  Future<List<GuardImportRow>> previewGuardImport(
      List<ActivityCreateRequest> requests, UserSessionState actor) async {
    _requireAdmin(actor);
    await requireOutputAuthority(actor);
    final preview = <GuardImportRow>[];
    final assignments = db.faaliyetPersonelAtamaTable;
    final activities = db.gunlukFaaliyetTable;
    final people = db.personelTable;
    for (final request in requests) {
      final guards = request.personnelAssignments
          .where((a) =>
              isGuardDuty(a.duty) &&
              _normalizeActivityName(request.faaliyetAdi) ==
                  _normalizeActivityName(importCardName(a.duty, '')))
          .toList();
      if (guards.isEmpty) continue;
      final cards = await (db.select(activities)
            ..where((a) => a.tarih.equals(request.tarih)))
          .get();
      final targets = cards
          .where((c) =>
              _normalizeActivityName(c.faaliyetAdi) ==
              _normalizeActivityName(request.faaliyetAdi))
          .toList();
      final rows = await (db.select(assignments).join([
        innerJoin(activities, activities.id.equalsExp(assignments.faaliyetId)),
        innerJoin(people, people.id.equalsExp(assignments.personelId)),
      ])
            ..where(activities.tarih.equals(request.tarih) &
                assignments.durum.equals(AssignmentStatus.reddedildi).not() &
                assignments.personelId.isIn(guards.map((a) => a.personnelId))))
          .get();
      final seenGuardIds = <int>{};
      for (final guard in guards) {
        if (!seenGuardIds.add(guard.personnelId)) continue;
        final matches = rows
            .where(
                (r) => r.readTable(assignments).personelId == guard.personnelId)
            .toList();
        final legacy = matches
            .where((r) => isGuardDuty(r.readTable(activities).faaliyetAdi))
            .toList();
        if (legacy.isEmpty) continue;
        final row = legacy.first;
        final old = row.readTable(assignments);
        final duty = _normalizeActivityName(guard.duty);
        final sameDuty = _normalizeActivityName(old.gorevVeyaIzin) == duty &&
            _normalizeActivityName(row.readTable(activities).faaliyetAdi) ==
                duty;
        final note = (old.aciklama ?? '').trim().toUpperCase();
        final safeNote = note.isEmpty ||
            note == duty ||
            note == 'Görev Türü: $duty'.toUpperCase();
        final person = row.readTable(people);
        preview.add((
          date: request.tarih,
          person: person.id,
          name: person.adSoyad,
          rank: person.rutbe,
          duty: guard.duty,
          source: old.id,
          sourceCardId: old.faaliyetId,
          target: targets.length == 1 ? targets.single.id : null,
          movable:
              sameDuty && safeNote && matches.length == 1 && targets.length <= 1
        ));
      }
    }
    return preview;
  }

  Future<ActivityBatchCreateResult> saveReviewedGuardImport(
    List<ActivityCreateRequest> requests,
    UserSessionState actor,
    List<GuardImportRow> approved,
  ) =>
      db.transaction(() async {
        final current = await previewGuardImport(requests, actor);
        if (current.length != approved.length ||
            !current.toSet().containsAll(approved)) {
          throw GuardImportChanged();
        }
        final remaining = <ActivityCreateRequest>[];
        final outcomes = <ActivityImportOutcome>[];
        final targetIds = <int>{};
        final movedFrom = <int>{};
        for (final request in requests) {
          await _requirePersonnelScope(actor, request.personnelAssignments);
          final pending = <PersonnelAssignmentInput>[];
          final seenInRequest = <int>{};
          int? target;
          for (final a in request.personnelAssignments) {
            if (!seenInRequest.add(a.personnelId)) continue;
            final match = current
                .where((r) =>
                    r.date == request.tarih &&
                    r.person == a.personnelId &&
                    r.duty == a.duty &&
                    _normalizeActivityName(request.faaliyetAdi) ==
                        _normalizeActivityName(importCardName(a.duty, '')))
                .firstOrNull;
            if (match == null) {
              pending.add(a);
              continue;
            }
            if (match.movable) {
              target ??= match.target ??
                  await db.into(db.gunlukFaaliyetTable).insert(
                      GunlukFaaliyetTableCompanion.insert(
                          faaliyetAdi: request.faaliyetAdi,
                          tarih: request.tarih,
                          olusturanKullanici: actor.username,
                          olusturmaTarihi: DateTime.now().toIso8601String()));
              final count = await (db.update(db.faaliyetPersonelAtamaTable)
                    ..where((r) => r.id.equals(match.source!)))
                  .write(FaaliyetPersonelAtamaTableCompanion(
                      faaliyetId: Value(target), aciklama: Value(a.duty)));
              if (count != 1) throw GuardImportChanged();
              movedFrom.add(match.sourceCardId);
              targetIds.add(target);
            }
            outcomes.add(ActivityImportOutcome(
                personnelId: match.person,
                name: match.name,
                rank: match.rank,
                activityName: request.faaliyetAdi,
                date: match.date,
                duty: match.duty,
                status: match.movable
                    ? ActivityImportStatus.added
                    : ActivityImportStatus.conflict));
          }
          if (pending.isNotEmpty) {
            remaining.add(ActivityCreateRequest(
                faaliyetAdi: request.faaliyetAdi,
                tarih: request.tarih,
                olusturanKullanici: request.olusturanKullanici,
                personnelAssignments: pending));
          }
        }
        final normal =
            await createActivitiesWithAssignments(remaining, actor: actor);
        if (movedFrom.isNotEmpty) {
          final assignments = db.faaliyetPersonelAtamaTable;
          final occupied = db.selectOnly(assignments)
            ..addColumns([assignments.faaliyetId]);
          await (db.delete(db.gunlukFaaliyetTable)
                ..where((card) =>
                    card.id.isIn(movedFrom) & card.id.isNotInQuery(occupied)))
              .go();
        }
        return ActivityBatchCreateResult(
            activityIds: {...targetIds, ...normal.activityIds}.toList(),
            addedAssignmentCount: normal.addedAssignmentCount +
                current.where((r) => r.movable).length,
            alreadyAssignedCount: normal.alreadyAssignedCount,
            skippedAssignmentCount: normal.skippedAssignmentCount +
                current.where((r) => !r.movable).length,
            outcomes: [...outcomes, ...normal.outcomes],
            conflictDescriptions: normal.conflictDescriptions);
      });
}
