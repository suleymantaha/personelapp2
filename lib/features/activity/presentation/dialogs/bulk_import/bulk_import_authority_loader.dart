import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/staged_bulk_import.dart';

class BulkImportAuthorityScope {
  const BulkImportAuthorityScope({
    required this.personnel,
    required this.squads,
    required this.authorityKey,
  });

  final List<PersonelTableData> personnel;
  final List<TimTableData> squads;
  final Object authorityKey;

  bool hasRevokedMatchedPersonnel(List<ParsedActivityBlock> blocks) {
    final authorizedIds = personnel.map((p) => p.id).toSet();
    return blocks.expand((b) => b.personnelList).any(
          (p) =>
              p.matchedPersonnelId != null &&
              p.matchedPersonnelId! > 0 &&
              !authorizedIds.contains(p.matchedPersonnelId),
        );
  }
}

Future<BulkImportAuthorityScope> loadBulkImportAuthorityScope(
  AppDatabase database,
  UserSessionState? actor,
) async {
  var canRead = actor != null;
  if (actor?.isAdmin == true) {
    try {
      await StagedBulkImport.requireActor(database, actor);
    } on StateError {
      canRead = false;
    }
  }
  final teamId = await StagedBulkImport.authorizedTeam(database, actor);
  final list = await (database.select(database.personelTable)
        ..where((p) => p.aktif.equals(true))
        ..where((p) => p.isDemo.equals(false)))
      .get();
  final squads = await database.select(database.timTable).get();
  final authorizedPersonnel = list
      .where(
        (p) =>
            canRead &&
            actor != null &&
            (actor.isAdmin || (teamId != null && p.timId == teamId)),
      )
      .toList();
  final authorizedSquads = squads
      .where(
        (t) => canRead && actor != null && (actor.isAdmin || t.id == teamId),
      )
      .toList();
  return BulkImportAuthorityScope(
    personnel: authorizedPersonnel,
    squads: authorizedSquads,
    authorityKey: (actor, teamId, canRead),
  );
}
