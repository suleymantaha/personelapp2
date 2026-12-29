import 'dart:ui' show Locale;
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:personelapp2/features/matrix/data/team_monthly_calendar_loader.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/team_duty_analytics_dto.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class MatrixRepository {
  MatrixRepository(this.db);

  final AppDatabase db;

  Stream<Map<int, Map<int, MatrixDayCell>>> watchMonthlyMatrix(
    String yearMonth, {
    int? timId,
    String? commanderUsername,
    Set<int>? personnelIds,
  }) {
    final monthStart = DateTime.tryParse('$yearMonth-01');
    if (monthStart == null) {
      return Stream.value(const <int, Map<int, MatrixDayCell>>{});
    }
    if (personnelIds != null && personnelIds.isEmpty) {
      return Stream.value(const <int, Map<int, MatrixDayCell>>{});
    }
    return db
        .customSelect(
          'SELECT 1 AS matrix_rev',
          readsFrom: {
            db.faaliyetPersonelAtamaTable,
            db.gunlukFaaliyetTable,
            db.raporKayitTable,
            db.personelTable,
            if (commanderUsername != null) ...{
              db.timTable,
              db.kullaniciTable,
            },
          },
        )
        .watch()
        .asyncMap(
          (_) => _loadMonthlyMatrix(
            yearMonth: yearMonth,
            monthStart: monthStart,
            timId: timId,
            commanderUsername: commanderUsername,
            personnelIds: personnelIds,
          ),
        );
  }

  Future<Map<int, Map<int, MatrixDayCell>>> _loadMonthlyMatrix({
    required String yearMonth,
    required DateTime monthStart,
    int? timId,
    String? commanderUsername,
    Set<int>? personnelIds,
  }) {
    return db.transaction(() async {
      final l10n = lookupAppLocalizations(const Locale('tr'));
      var effectiveTimId = timId;
      if (commanderUsername != null) {
        final commanderRows = await (db.select(db.kullaniciTable).join([
          innerJoin(
            db.timTable,
            (db.timTable.id.equalsExp(db.kullaniciTable.timId) |
                    db.kullaniciTable.timId.isNull()) &
                db.timTable.timKomutaniId.equalsExp(db.kullaniciTable.id),
          ),
        ])
              ..where(
                db.kullaniciTable.kullaniciAdi.equals(commanderUsername) &
                    db.kullaniciTable.rol
                        .equals(UserRole.teamCommander.storageValue),
              ))
            .get();
        if (commanderRows.length != 1) {
          return const <int, Map<int, MatrixDayCell>>{};
        }
        final resolvedTimId = commanderRows.single.readTable(db.timTable).id;
        if (effectiveTimId != null && effectiveTimId != resolvedTimId) {
          return const <int, Map<int, MatrixDayCell>>{};
        }
        effectiveTimId = resolvedTimId;
      }

      final fmt = DateFormat('yyyy-MM-dd');
      final prevDayStr = fmt.format(
        DateTime(monthStart.year, monthStart.month, 0),
      );
      final monthStartStr = fmt.format(monthStart);
      final monthEndDate = DateTime(monthStart.year, monthStart.month + 1, 0);
      final nextMonth = DateTime(monthStart.year, monthStart.month + 1);
      final nextMonthStr = fmt.format(nextMonth);
      final daysInMonth = monthEndDate.day;

      final query = db.select(db.faaliyetPersonelAtamaTable).join([
        innerJoin(
          db.gunlukFaaliyetTable,
          db.gunlukFaaliyetTable.id.equalsExp(
            db.faaliyetPersonelAtamaTable.faaliyetId,
          ),
        ),
      ])
        ..where(
          db.gunlukFaaliyetTable.tarih.isBiggerOrEqualValue(prevDayStr) &
              db.gunlukFaaliyetTable.tarih.isSmallerThanValue(nextMonthStr),
        );

      if (effectiveTimId != null) {
        query.where(
          db.faaliyetPersonelAtamaTable.gorevTimId.equals(effectiveTimId),
        );
      }
      if (personnelIds != null) {
        query.where(
          db.faaliyetPersonelAtamaTable.personelId.isIn(personnelIds),
        );
      }

      final rows = await query.get();
      final entriesByPersonAndDay = <int, Map<int, List<MatrixDayEntry>>>{};
      for (final row in rows) {
        final assignment = row.readTable(db.faaliyetPersonelAtamaTable);
        if (assignment.durum == AssignmentStatus.reddedildi) continue;
        final activity = row.readTable(db.gunlukFaaliyetTable);
        final coveredDates = DutyCoverage.coveredDates(
          startDate: activity.tarih,
          duty: assignment.gorevVeyaIzin,
        );
        for (var index = 0; index < coveredDates.length; index++) {
          final coveredDate = coveredDates[index];
          if (!coveredDate.startsWith(yearMonth) || coveredDate.length < 10) {
            continue;
          }
          final day = int.tryParse(coveredDate.substring(8, 10));
          if (day == null || day < 1 || day > daysInMonth) continue;
          final personDays = entriesByPersonAndDay.putIfAbsent(
            assignment.personelId,
            () => {},
          );
          personDays.putIfAbsent(day, () => []).add(
                MatrixDayEntry(
                  activityId: activity.id,
                  assignmentId: assignment.id,
                  activityName: activity.faaliyetAdi,
                  duty: assignment.gorevVeyaIzin,
                  assignmentStatus: assignment.durum,
                  sourceDate: activity.tarih,
                  isContinuationDay: index > 0,
                  note: assignment.aciklama,
                  taskTeamId: assignment.gorevTimId,
                ),
              );
        }
      }

      final reportQuery = db.select(db.raporKayitTable).join([
        innerJoin(
          db.personelTable,
          db.personelTable.id.equalsExp(db.raporKayitTable.personelId),
        ),
      ])
        ..where(
          db.personelTable.isDemo.equals(false) &
              db.raporKayitTable.raporBaslangic
                  .isSmallerThanValue(nextMonthStr) &
              db.raporKayitTable.raporBitis
                  .isBiggerOrEqualValue(monthStartStr),
        );
      if (personnelIds != null) {
        reportQuery.where(db.raporKayitTable.personelId.isIn(personnelIds));
      }
      final reportRows = await reportQuery.get();
      final monthStartDay = DateTime(monthStart.year, monthStart.month, 1);
      final monthEndDay =
          DateTime(monthEndDate.year, monthEndDate.month, monthEndDate.day);

      for (final row in reportRows) {
        final report = row.readTable(db.raporKayitTable);
        final person = row.readTable(db.personelTable);
        if (effectiveTimId != null &&
            person.timId != effectiveTimId &&
            !entriesByPersonAndDay.containsKey(person.id)) {
          continue;
        }
        final start = DateTime.tryParse(report.raporBaslangic);
        final end = DateTime.tryParse(report.raporBitis);
        if (start == null || end == null) continue;
        final reportStartDay = DateTime(start.year, start.month, start.day);
        final reportEndDay = DateTime(end.year, end.month, end.day);
        final loopStart = reportStartDay.isBefore(monthStartDay)
            ? monthStartDay
            : reportStartDay;
        final loopEnd =
            reportEndDay.isAfter(monthEndDay) ? monthEndDay : reportEndDay;
        if (loopStart.isAfter(loopEnd)) continue;

        for (var d = loopStart;
            !d.isAfter(loopEnd);
            d = DateTime(d.year, d.month, d.day + 1)) {
          final dateStr = fmt.format(d);
          final personDays = entriesByPersonAndDay.putIfAbsent(
            person.id,
            () => {},
          );
          personDays.putIfAbsent(d.day, () => []).add(
                MatrixDayEntry(
                  activityId: -report.id,
                  activityName: l10n.matrixMedicalReportCardName,
                  duty: DutyOrLeaveType.raporlu,
                  assignmentStatus: AssignmentStatus.onaylandi,
                  sourceDate: report.raporBaslangic,
                  isContinuationDay: dateStr != report.raporBaslangic,
                  note: report.aciklama,
                  taskTeamId: effectiveTimId ?? person.timId,
                ),
              );
        }
      }

      return entriesByPersonAndDay.map(
        (personnelId, days) => MapEntry(
          personnelId,
          days.map(
            (day, entries) => MapEntry(day, MatrixDayCell.fromEntries(entries)),
          ),
        ),
      );
    });
  }

  /// Belirli bir timin ilgili yıldaki ve aydaki takvim ve analitik verisini hesaplar.
  Future<TeamMonthlyCalendarDto> getTeamMonthlyCalendar({
    required int timId,
    required String timAdi,
    required int year,
    required int month,
  }) =>
      loadTeamMonthlyCalendar(
        db,
        timId: timId,
        timAdi: timAdi,
        year: year,
        month: month,
      );
}
