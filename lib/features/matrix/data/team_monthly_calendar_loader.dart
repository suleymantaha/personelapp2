import 'dart:ui' show Locale;
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/duty_abbreviation_mapper.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/domain/duty_coverage.dart';
import 'package:personelapp2/features/matrix/domain/team_duty_analytics_dto.dart';
import 'package:personelapp2/features/personnel/domain/personnel_display_order.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

const _teamHistoryAddedAction = 'eklendi';

/// Loads a team's monthly calendar and duty load summary within a transaction.
Future<TeamMonthlyCalendarDto> loadTeamMonthlyCalendar(
  AppDatabase db, {
  required int timId,
  required String timAdi,
  required int year,
  required int month,
}) {
  return db.transaction(() async {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final yearMonth = '$year-${month.toString().padLeft(2, '0')}';
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final prevMonthEnd = DateTime(year, month, 0);
    final nextMonth = DateTime(year, month + 1);
    final dateFmt = DateFormat('yyyy-MM-dd');

    final people = await (db.select(db.personelTable)
          ..where((p) => p.isDemo.equals(false)))
        .get();
    final personnelById = {for (final p in people) p.id: p};

    final history = await (db.select(db.timUyelikGecmisiTable)
          ..where(
            (h) => h.tarih.isSmallerThanValue(dateFmt.format(nextMonth)),
          )
          ..orderBy([
            (h) => OrderingTerm.desc(h.tarih),
            (h) => OrderingTerm.desc(h.id),
          ]))
        .get();
    final historyByPerson = <int, List<TimUyelikGecmisiTableData>>{};
    for (final entry in history) {
      historyByPerson.putIfAbsent(entry.personelId, () => []).add(entry);
    }
    for (final list in historyByPerson.values) {
      list.sort((a, b) {
        final cmp =
            b.tarih.split('T').first.compareTo(a.tarih.split('T').first);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    }

    final rows = await (db.select(db.faaliyetPersonelAtamaTable).join([
      innerJoin(
        db.gunlukFaaliyetTable,
        db.gunlukFaaliyetTable.id.equalsExp(
          db.faaliyetPersonelAtamaTable.faaliyetId,
        ),
      ),
    ])
          ..where(
            db.gunlukFaaliyetTable.tarih
                    .isBiggerOrEqualValue(dateFmt.format(prevMonthEnd)) &
                db.gunlukFaaliyetTable.tarih
                    .isSmallerThanValue(dateFmt.format(nextMonth)),
          ))
        .get();

    final groupedByDay = <int, Map<({String duty, String status}), Set<int>>>{};
    final continuingByDay =
        <int, Map<({String duty, String status}), Set<int>>>{};
    var unknownTeamCount = 0;

    for (final row in rows) {
      final assignment = row.readTable(db.faaliyetPersonelAtamaTable);
      if (assignment.durum == AssignmentStatus.reddedildi ||
          !personnelById.containsKey(assignment.personelId)) {
        continue;
      }
      final activity = row.readTable(db.gunlukFaaliyetTable);
      final dates = DutyCoverage.coveredDates(
        startDate: activity.tarih,
        duty: assignment.gorevVeyaIzin,
      );
      if (assignment.gorevTimId == null &&
          assignment.gorevTimAdi == null &&
          dates.any((d) => d.startsWith(yearMonth))) {
        unknownTeamCount++;
      }
      if (assignment.gorevTimId != timId) continue;

      for (final date in dates.where((d) => d.startsWith(yearMonth))) {
        if (date.length < 10) continue;
        final day = int.tryParse(date.substring(8, 10));
        if (day == null || day < 1 || day > daysInMonth) continue;
        final key = (
          duty: TurkishStringNormalizer.toUpperTr(
            assignment.gorevVeyaIzin.trim(),
          ),
          status: assignment.durum,
        );
        groupedByDay
            .putIfAbsent(day, () => {})
            .putIfAbsent(key, () => {})
            .add(assignment.personelId);
        if (date != activity.tarih) {
          continuingByDay
              .putIfAbsent(day, () => {})
              .putIfAbsent(key, () => {})
              .add(assignment.personelId);
        }
      }
    }

    final calendarDays = <TeamDayDutyDto>[];
    final distribution = <String, int>{};
    var operationalDays = 0;
    var personnelDutyDays = 0;
    var availablePersonnelDays = 0;
    var rosterHistoryKnown = unknownTeamCount == 0;

    for (var day = 1; day <= daysInMonth; day++) {
      final date = '$yearMonth-${day.toString().padLeft(2, '0')}';
      final groups = <TeamDutyGroupDto>[];
      final allIds = <int>{};
      final operationalIds = <int>{};
      final dutyTypes = <String>{};
      final availableIds = <int>{};

      for (final person in people) {
        final events =
            historyByPerson[person.id] ?? const <TimUyelikGecmisiTableData>[];
        final last = events
            .where((h) => h.tarih.split('T').first.compareTo(date) <= 0)
            .firstOrNull;
        if (last != null) {
          if (last.islem == _teamHistoryAddedAction && last.timId == timId) {
            availableIds.add(person.id);
          }
        } else if (person.timId == timId &&
            person.kayitTarihi.split('T').first.compareTo(date) <= 0) {
          rosterHistoryKnown = false;
        }
      }

      for (final entry in (groupedByDay[day] ?? {}).entries) {
        final ids = entry.value.toList()
          ..sort(
            (a, b) => comparePersonnelWithinTeam(
              personnelById[a]!,
              personnelById[b]!,
            ),
          );
        allIds.addAll(ids);
        if (DutyOrLeaveType.isApprovedOperationalDuty(
          entry.key.duty,
          entry.key.status,
        )) {
          operationalIds.addAll(ids);
          dutyTypes.add(entry.key.duty);
        }
        groups.add(
          TeamDutyGroupDto(
            gorev: entry.key.duty,
            durum: entry.key.status,
            personelIds: ids,
            personelAdlari:
                ids.map((id) => personnelById[id]!.adSoyad).toList(),
            devamEdenPersonelIds:
                (continuingByDay[day]?[entry.key] ?? {}).toList(),
          ),
        );
      }

      groups.sort(
        (a, b) => '${a.gorev}|${a.durum}'.compareTo('${b.gorev}|${b.durum}'),
      );
      availableIds.addAll(operationalIds);
      availablePersonnelDays += availableIds.length;
      personnelDutyDays += operationalIds.length;
      if (operationalIds.isNotEmpty) operationalDays++;
      for (final duty in dutyTypes) {
        distribution[duty] = (distribution[duty] ?? 0) + 1;
      }

      calendarDays.add(
        TeamDayDutyDto(
          tarih: date,
          gunIndex: day,
          gorevKodu: groups.isEmpty
              ? ''
              : groups.length == 1
                  ? DutyAbbreviationMapper.getAbbreviation(groups.single.gorev)
                  : l10n.matrixGroupCountLabel(groups.length),
          gorevTamAdi: groups.isEmpty
              ? l10n.matrixFreeOrEmptyDay
              : groups.length == 1
                  ? groups.single.gorev
                  : l10n.matrixDutyStatusGroupCount(groups.length),
          gorevliPersonelAdlari: (allIds.toList()
                ..sort(
                  (a, b) => comparePersonnelWithinTeam(
                    personnelById[a]!,
                    personnelById[b]!,
                  ),
                ))
              .map((id) => personnelById[id]!.adSoyad)
              .toList(),
          gorevGruplari: groups,
        ),
      );
    }

    return TeamMonthlyCalendarDto(
      timId: timId,
      timAdi: timAdi,
      yil: year,
      ay: month,
      gunler: calendarDays,
      ozet: TeamDutySummaryDto(
        timId: timId,
        timAdi: timAdi,
        toplamGorevGunSayisi: operationalDays,
        toplamGorevSaati: 0,
        aktifPersonelSayisi:
            people.where((p) => p.aktif && p.timId == timId).length,
        ortalamaYukYuzdesi: rosterHistoryKnown && availablePersonnelDays > 0
            ? 100 * personnelDutyDays / availablePersonnelDays
            : 0,
        gorevTuruDagilimi: distribution,
        toplamPersonelGorevGunu: personnelDutyDays,
        bilinmeyenTimAtamaSayisi: unknownTeamCount,
        yukHesabiTam: rosterHistoryKnown,
      ),
    );
  });
}
