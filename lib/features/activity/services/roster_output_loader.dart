import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/services/combined_heybet_excel_service.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';

class RosterOutputSessionException implements Exception {}

Future<int?> requireRosterOutputTeam(ProviderContainer container) async {
  final session = container.read(userSessionProvider);
  if (session == null) throw RosterOutputSessionException();
  return container
      .read(activityRepositoryProvider)
      .requireOutputAuthority(session);
}

Future<List<MilitaryRosterRow>> loadRosterOutputRows(
  ProviderContainer container,
  String date,
  List<GunlukFaaliyetTableData> sources,
  int? selectedSquadId,
) async {
  final db = container.read(databaseProvider);
  return db.transaction(() async {
    final team = await requireRosterOutputTeam(container);
    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    return CombinedHeybetExcelService(db).buildSelected(
      date: date,
      sources: sources,
      personnelById: {for (final person in people) person.id: person},
      squadNames: {for (final squad in squads) squad.id: squad.timAdi},
      authorizedTeamId: team,
      selectedSquadId: selectedSquadId,
    );
  });
}

Future<({List<GunlukFaaliyetTableData> current, List<GunlukFaaliyetTableData> previous})>
    loadRosterOutputDayCards(
  ProviderContainer container, {
  required String date,
  required int? selectedSquadId,
}) async {
  final db = container.read(databaseProvider);
  final lists = await db.transaction(() async {
    final service = CombinedHeybetExcelService(db);
    final team = await requireRosterOutputTeam(container);
    final day = DateFormat('yyyy-MM-dd').parseStrict(date);
    final previous = DateFormat('yyyy-MM-dd')
        .format(DateTime(day.year, day.month, day.day - 1));
    return Future.wait([
      service.listActivitiesForDate(
        date,
        authorizedTeamId: team,
        selectedSquadId: selectedSquadId,
      ),
      service.listActivitiesForDate(
        previous,
        authorizedTeamId: team,
        selectedSquadId: selectedSquadId,
      ),
    ]);
  });
  return (current: lists[0], previous: lists[1]);
}
