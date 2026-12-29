import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_personnel_order.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_management_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import 'package:personelapp2/features/matrix/services/excel_xml_generator.dart';

UserSessionState? resolveEffectiveMatrixSession(
  UserSessionState? storedSession,
  int? authorizedTeam,
) {
  if (storedSession == null || storedSession.isAdmin) return storedSession;
  return UserSessionState(
    username: storedSession.username,
    role: storedSession.role,
    timId: authorizedTeam,
  );
}

List<PersonelTableData> personnelAvailableToMatrixSession(
  List<PersonelTableData> personnel,
  UserSessionState? session,
  Map<int, Map<int, MatrixDayCell>> matrixData,
) {
  return personnel.where((person) {
    if (!person.aktif && !matrixData.containsKey(person.id)) return false;
    if (session == null || session.isAdmin) return true;
    return session.timId != null &&
        (person.timId == session.timId || matrixData.containsKey(person.id));
  }).toList();
}

int? displayTeamIdForMatrixMonth(
  PersonelTableData person,
  DateTime selectedMonth,
  Map<int, Map<int, MatrixDayCell>> matrixData,
) {
  final now = DateTime.now();
  final isPastMonth = selectedMonth.year < now.year ||
      (selectedMonth.year == now.year && selectedMonth.month < now.month);
  if (person.aktif && person.timId != null && !isPastMonth) {
    return person.timId;
  }
  final taskTeams = (matrixData[person.id]?.values ?? const <MatrixDayCell>[])
      .expand((cell) => cell.entries)
      .map((entry) => entry.taskTeamId)
      .whereType<int>()
      .toSet();
  if (taskTeams.length == 1) return taskTeams.single;
  return person.timId;
}

bool matchesMatrixPersonnelSearch(PersonelTableData person, String rawQuery) {
  final query = TurkishStringNormalizer.foldAscii(rawQuery.trim());
  if (query.isEmpty) return true;
  final searchable = TurkishStringNormalizer.foldAscii(
    '${person.adSoyad} ${person.rutbe}',
  );
  return searchable.contains(query);
}

Future<void> openMatrixTeamCalendar({
  required BuildContext context,
  required WidgetRef ref,
  required DateTime selectedMonth,
  required int? timId,
  required String timAdi,
}) async {
  if (timId == null) return;
  try {
    final session = ref.read(userSessionProvider);
    if (session?.isAdmin != true) {
      final team = session == null
          ? null
          : await ref
              .read(personnelRepositoryProvider)
              .currentCommanderTeam(session.username);
      if (team != timId) return;
    }
    if (!context.mounted) return;
    final repository = ref.read(matrixRepositoryProvider);
    final calendarData = await repository.getTeamMonthlyCalendar(
      timId: timId,
      timAdi: timAdi,
      year: selectedMonth.year,
      month: selectedMonth.month,
    );
    if (!context.mounted) return;
    await TeamDutyCalendarModal.show(
      context,
      calendarData: calendarData,
    );
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${context.l10n.commonError}: $e')),
      );
    }
  }
}

Future<void> openMatrixCellDetails({
  required BuildContext context,
  required WidgetRef ref,
  required DateTime selectedMonth,
  required PersonelTableData person,
  required int day,
  required MatrixDayCell? cell,
  Map<int, MatrixDayCell> statusByDay = const {},
}) {
  final date = DateTime(selectedMonth.year, selectedMonth.month, day);
  final storedSession = ref.read(userSessionProvider);
  final authorizedTeam = storedSession?.isAdmin == false
      ? ref.read(commanderAuthorityProvider).valueOrNull
      : null;
  final session = resolveEffectiveMatrixSession(storedSession, authorizedTeam);
  return MatrixDayManagementSheet.show(
    context,
    person: person,
    date: date,
    cell: cell,
    session: session,
    statusByDay: statusByDay,
  );
}

Future<void> exportMonthlyMatrix({
  required BuildContext context,
  required WidgetRef ref,
  required DateTime selectedMonth,
  required List<PersonelTableData> personnel,
}) async {
  final l10n = context.l10n;
  try {
    final session = ref.read(userSessionProvider);
    if (session == null) throw StateError(l10n.commonSessionNotVerified);
    final team = session.isAdmin
        ? null
        : await ref
            .read(personnelRepositoryProvider)
            .currentCommanderTeam(session.username);
    if (!session.isAdmin && team == null) {
      throw StateError(l10n.rosterOutputCommanderTeamRevoked);
    }
    final month = DateFormat('yyyy-MM').format(selectedMonth);
    final currentMatrix = await ref
        .read(matrixRepositoryProvider)
        .watchMonthlyMatrix(
          month,
          commanderUsername: session.isAdmin ? null : session.username,
        )
        .first;
    final latestPeople = await ref
        .read(personnelRepositoryProvider)
        .watchAllPersonnelSorted(includeInactive: true)
        .first;
    final currentSession = resolveEffectiveMatrixSession(session, team);
    final selectedIds = personnel.map((person) => person.id).toSet();
    final currentPeople = personnelAvailableToMatrixSession(
      latestPeople,
      currentSession,
      currentMatrix,
    ).where((person) => selectedIds.contains(person.id)).toList();
    if (currentPeople.isEmpty) {
      throw StateError(l10n.matrixNoAuthorizedRecordsForExport);
    }
    if (!context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final shareOrigin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    await ExcelXmlGenerator.exportAndShareXml(
      personnel: orderMatrixPersonnel(
        currentPeople,
        ref.read(allSquadsProvider).valueOrNull ?? [],
      ),
      matrixData: currentMatrix,
      year: selectedMonth.year,
      month: selectedMonth.month,
      sharePositionOrigin: shareOrigin,
    );
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.matrixExportFailed('$error'))),
      );
    }
  }
}
