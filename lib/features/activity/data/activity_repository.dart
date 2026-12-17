import 'dart:async';
import 'dart:ui' show Locale;

import 'package:personelapp2/features/activity/domain/heybet_shift.dart';

import 'package:drift/drift.dart';
import 'package:personelapp2/core/auth/domain/authorization_exception.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/services/task_team_history.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:personelapp2/features/activity/domain/models/activity_create_request.dart';

import 'package:personelapp2/features/activity/data/activity_repository_results.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

export 'package:personelapp2/features/activity/domain/models/activity_create_request.dart';
export 'package:personelapp2/features/activity/data/activity_repository_results.dart';

part 'activity_repository_dates.dart';
part 'activity_repository_date_teams.dart';
part 'activity_repository_queries.dart';
part 'activity_repository_conflicts.dart';
part 'activity_repository_import_outcomes.dart';
part 'activity_repository_assignments.dart';
part 'activity_repository_transfers.dart';
part 'activity_repository_task_teams.dart';
part 'activity_repository_copy.dart';
part 'activity_repository_output.dart';
part 'activity_repository_guard_import.dart';

class ActivityRepository {
  ActivityRepository(this.db);

  final AppDatabase db;

  static AppLocalizations get _repoL10n =>
      lookupAppLocalizations(const Locale('tr'));

  AppLocalizations get _l10n => _repoL10n;

  Future<int> deleteActivity(
      {required int activityId, required UserSessionState actor}) {
    _requireAdmin(actor);
    return db.transaction(() async {
      await requireOutputAuthority(actor);
      return (db.delete(db.gunlukFaaliyetTable)
            ..where((t) => t.id.equals(activityId)))
          .go();
    });
  }

  void _requireAdmin(UserSessionState actor) {
    if (!actor.isAdmin) {
      throw AuthorizationException(_l10n.activityRepoAdminOnlyError);
    }
  }

  Future<void> _requirePersonnelScope(
    UserSessionState actor,
    List<PersonnelAssignmentInput> assignments,
  ) async {
    final teamId = await requireOutputAuthority(actor);
    final personnelIds = assignments.map((item) => item.personnelId).toSet();
    if (personnelIds.isEmpty) return;

    final personnel = await (db.select(db.personelTable)
          ..where((table) => table.id.isIn(personnelIds)))
        .get();
    if (personnel.length != personnelIds.length) {
      throw AuthorizationException(_l10n.activityRepoPersonnelNotFoundError);
    }
    if (personnel.any((p) => !p.aktif || p.isDemo)) {
      throw AuthorizationException(
        _l10n.activityRepoActivePersonnelRequiredError,
      );
    }
    if (actor.isAdmin) return;

    if (personnel.any((person) => person.timId != teamId) ||
        assignments.any((a) =>
            a.isOutsideTeam || (a.teamId != null && a.teamId != teamId))) {
      throw AuthorizationException(
        _l10n.activityRepoCommanderOwnSquadOnlyError,
      );
    }
  }

  Future<FaaliyetPersonelAtamaTableCompanion> _newAssignment({
    required int faaliyetId,
    required int personelId,
    required String gorevVeyaIzin,
    required String durum,
    required UserSessionState actor,
    Value<String?> aciklama = const Value.absent(),
    int? taskTeamId,
    bool isOutsideTeam = false,
    FaaliyetPersonelAtamaTableData? sourceAssignment,
  }) async {
    final activity = await (db.select(db.gunlukFaaliyetTable)
          ..where((f) => f.id.equals(faaliyetId)))
        .getSingle();
    final snapshot = await _snapshotForAssignment(
        personelId, activity.tarih, actor,
        taskTeamId: taskTeamId,
        isOutsideTeam: isOutsideTeam,
        source: sourceAssignment);
    return FaaliyetPersonelAtamaTableCompanion.insert(
      faaliyetId: faaliyetId,
      personelId: personelId,
      gorevVeyaIzin: gorevVeyaIzin,
      durum: durum,
      aciklama: aciklama,
      gorevTimId: Value(snapshot.$1),
      gorevTimAdi: Value(snapshot.$2),
    );
  }

  String _normalizeActivityName(String value) =>
      TurkishStringNormalizer.toUpperTr(
        value.trim().replaceAll(RegExp(r'\s+'), ' '),
      );

  String _normalizeNote(String? value) {
    final note = value?.trim() ?? '';
    return note.replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isValidIsoDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return false;
    final canonical = '${parsed.year.toString().padLeft(4, '0')}-'
        '${parsed.month.toString().padLeft(2, '0')}-'
        '${parsed.day.toString().padLeft(2, '0')}';
    return canonical == value;
  }
}
