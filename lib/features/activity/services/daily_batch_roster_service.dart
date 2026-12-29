import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/features/activity/domain/activity_assignment_order.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_models.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_rank_order.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';

export 'package:personelapp2/features/activity/services/daily_batch_roster_models.dart';

/// Builds and exports single-day or date-range grouped rosters using the exact
/// same master archive row format used in `ActivityArchiveScreen`
/// (`orderAssignmentsForExport` + `MilitaryStructureHelper`).
class DailyBatchRosterService {
  const DailyBatchRosterService(this.db);
  final AppDatabase db;

  Future<List<DailyBatchGroupPlan>> buildGroupPlans({
    required String date,
    required List<DailyOutputGroup> groups,
    required Set<String> carryoverRules,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final rangePlans = await buildRangeGroupPlans(
      startDate: date,
      endDate: date,
      groups: groups,
      carryoverRules: carryoverRules,
      authorizedTeamId: authorizedTeamId,
      selectedSquadId: selectedSquadId,
    );
    return [for (final rp in rangePlans) rp.dayPlans.single];
  }

  Future<List<ArchiveRangeGroupPlan>> buildRangeGroupPlans({
    required String startDate,
    required String endDate,
    required List<DailyOutputGroup> groups,
    required Set<String> carryoverRules,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final fmt = DateFormat('yyyy-MM-dd');
    var start = fmt.parseStrict(startDate);
    var end = fmt.parseStrict(endDate);
    if (end.isBefore(start)) {
      final tmp = start;
      start = end;
      end = tmp;
    }
    final normalizedStart = fmt.format(start);
    final normalizedEnd = fmt.format(end);
    final needsCarryover =
        groups.any((g) => g.includePreviousDayCarryover) &&
            carryoverRules.isNotEmpty;
    final queryStart = needsCarryover
        ? fmt.format(DateTime(start.year, start.month, start.day - 1))
        : normalizedStart;

    return db.transaction(() async {
      final activities = await (db.select(db.gunlukFaaliyetTable)
            ..where(
              (t) =>
                  t.tarih.isBiggerOrEqualValue(queryStart) &
                  t.tarih.isSmallerOrEqualValue(normalizedEnd),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

      final ids = activities.map((a) => a.id).toList();
      final assignments = ids.isEmpty
          ? const <FaaliyetPersonelAtamaTableData>[]
          : await (db.select(db.faaliyetPersonelAtamaTable)
                ..where((a) => a.faaliyetId.isIn(ids)))
              .get();

      final peopleByCard = <int, Set<int>>{};
      final dutiesByCard = <int, Set<String>>{};
      for (final a in assignments) {
        if (!DutyOrLeaveType.isApprovedOperationalDuty(
            a.gorevVeyaIzin, a.durum)) {
          continue;
        }
        if (authorizedTeamId != null && a.gorevTimId != authorizedTeamId) {
          continue;
        }
        if (selectedSquadId != null && a.gorevTimId != selectedSquadId) {
          continue;
        }
        peopleByCard.putIfAbsent(a.faaliyetId, () => <int>{}).add(a.personelId);
        dutiesByCard
            .putIfAbsent(a.faaliyetId, () => <String>{})
            .add(a.gorevVeyaIzin);
      }

      final byDate = <String, List<GunlukFaaliyetTableData>>{};
      for (final card in activities) {
        final hasAccess = authorizedTeamId == null && selectedSquadId == null
            ? true
            : (peopleByCard[card.id]?.isNotEmpty ?? false);
        if (!hasAccess) continue;
        byDate.putIfAbsent(card.tarih, () => []).add(card);
      }

      final dates = <DateTime>[];
      for (var d = start;
          !d.isAfter(end);
          d = DateTime(d.year, d.month, d.day + 1)) {
        dates.add(d);
      }

      return [
        for (final group in groups)
          ArchiveRangeGroupPlan(
            group: group,
            startDate: normalizedStart,
            endDate: normalizedEnd,
            dayPlans: List.unmodifiable([
              for (final d in dates)
                _buildSingleDayPlan(
                  day: d,
                  fmt: fmt,
                  group: group,
                  carryoverRules: carryoverRules,
                  byDate: byDate,
                  peopleByCard: peopleByCard,
                  dutiesByCard: dutiesByCard,
                ),
            ]),
          ),
      ];
    });
  }

  DailyBatchGroupPlan _buildSingleDayPlan({
    required DateTime day,
    required DateFormat fmt,
    required DailyOutputGroup group,
    required Set<String> carryoverRules,
    required Map<String, List<GunlukFaaliyetTableData>> byDate,
    required Map<int, Set<int>> peopleByCard,
    required Map<int, Set<String>> dutiesByCard,
  }) {
    final dateStr = fmt.format(day);
    final prevStr = fmt.format(DateTime(day.year, day.month, day.day - 1));
    final currentCards = byDate[dateStr] ?? const <GunlukFaaliyetTableData>[];
    final previousCards = group.includePreviousDayCarryover
        ? (byDate[prevStr] ?? const <GunlukFaaliyetTableData>[])
        : const <GunlukFaaliyetTableData>[];
    final cardPeople = <int, Set<int>>{
      for (final c in [...currentCards, ...previousCards])
        c.id: Set<int>.unmodifiable(peopleByCard[c.id] ?? const <int>{}),
    };
    final selectedPreviousIds = group.includePreviousDayCarryover &&
            carryoverRules.isNotEmpty
        ? [
            for (final c in previousCards)
              if ((peopleByCard[c.id]?.isNotEmpty ?? false) &&
                  CarryoverDutyPreferences.matchesCard(
                    cardName: c.faaliyetAdi,
                    assignmentDuties: dutiesByCard[c.id] ?? const <String>{},
                    rules: carryoverRules,
                  ))
                c.id,
          ]
        : const <int>[];

    return DailyBatchGroupPlan(
      group: group,
      date: dateStr,
      currentCards: List.unmodifiable(currentCards),
      previousCards: List.unmodifiable(previousCards),
      selectedCurrentIds: [
        for (final c in currentCards)
          if ((peopleByCard[c.id]?.isNotEmpty ?? false) &&
              DailyOutputGroupPreferences.matchesCard(
                cardName: c.faaliyetAdi,
                assignmentDuties: dutiesByCard[c.id] ?? const <String>{},
                group: group,
              ))
            c.id,
      ],
      selectedPreviousIds: selectedPreviousIds,
      cardPeople: Map.unmodifiable(cardPeople),
    );
  }

  Future<List<MilitaryRosterRow>> buildArchiveRowsForPlan({
    required DailyBatchGroupPlan plan,
    required Map<int, PersonelTableData> personnelById,
    required Map<int, String> squadNames,
    required Map<int, int?> squadOrders,
    bool rankOrdered = false,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final sourceIds = plan.selectedSources.map((s) => s.id).toList();
    if (sourceIds.isEmpty) return const <MilitaryRosterRow>[];

    final allAssignments = await (db.select(db.faaliyetPersonelAtamaTable)
          ..where((a) => a.faaliyetId.isIn(sourceIds)))
        .get();

    final filtered = [
      for (final a in allAssignments)
        if (DutyOrLeaveType.isApprovedOperationalDuty(
                a.gorevVeyaIzin, a.durum) &&
            (authorizedTeamId == null || a.gorevTimId == authorizedTeamId) &&
            (selectedSquadId == null || a.gorevTimId == selectedSquadId))
          a,
    ];
    if (filtered.isEmpty) return const <MilitaryRosterRow>[];

    final orderedAssignments = orderAssignmentsForExport(
      filtered,
      personnelById,
      squadNames,
      squadOrders: squadOrders,
    );

    final rows = <MilitaryRosterRow>[];
    for (final atama in orderedAssignments) {
      final p = personnelById[atama.personelId];
      final timName = atama.gorevTimAdi ??
          squadNames[atama.gorevTimId] ??
          p?.birlik ??
          '';
      rows.add(
        MilitaryRosterRow(
          sNu: rows.length + 1,
          birligi: MilitaryStructureHelper.getRosterBirlikName(
            timName: timName,
            birlik: p?.birlik ?? '',
            duty: atama.gorevVeyaIzin,
          ),
          rutbe: p?.rutbe ?? '',
          adSoyad: p?.adSoyad ?? '#${atama.personelId}',
          diger: MilitaryStructureHelper.getDigerCellText(
            atama.gorevVeyaIzin,
            aciklama: atama.aciklama,
          ),
          groupCode: MilitaryStructureHelper.getRosterGroupCode(
            atama.gorevVeyaIzin,
          ),
          personelId: atama.personelId,
        ),
      );
    }

    return rankOrdered ? rankOrderedRosterRows(rows) : rows;
  }

  Future<List<MonthlyBatchGeneratedFile>> generateRangeMultiSheetWorkbooks({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) =>
      DailyBatchRosterExporter(this).generateRangeMultiSheetWorkbooks(
        rangePlans: rangePlans,
        signers: signers,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );

  Future<MonthlyBatchGeneratedFile?> generateMultiSheetExcel({
    required String date,
    required List<DailyBatchGroupPlan> plans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) =>
      DailyBatchRosterExporter(this).generateMultiSheetExcel(
        date: date,
        plans: plans,
        signers: signers,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );

  Future<MonthlyBatchExportResult> generateRangeSeparateFiles({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) =>
      DailyBatchRosterExporter(this).generateRangeSeparateFiles(
        rangePlans: rangePlans,
        format: format,
        signers: signers,
        pdfStyle: pdfStyle,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );

  Future<MonthlyBatchExportResult> generateSeparateFiles({
    required String date,
    required List<DailyBatchGroupPlan> plans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) =>
      DailyBatchRosterExporter(this).generateSeparateFiles(
        date: date,
        plans: plans,
        format: format,
        signers: signers,
        pdfStyle: pdfStyle,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
}
