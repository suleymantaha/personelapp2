import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/export_file_name_helper.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/features/activity/domain/activity_assignment_order.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/exporter/excel_xlsx_generator.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_rank_order.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';

class DailyBatchGroupPlan {
  const DailyBatchGroupPlan({
    required this.group,
    required this.date,
    required this.currentCards,
    required this.previousCards,
    required this.selectedCurrentIds,
    required this.selectedPreviousIds,
    required this.cardPeople,
    this.isCustomized = false,
  });

  final DailyOutputGroup group;
  final String date;
  final List<GunlukFaaliyetTableData> currentCards;
  final List<GunlukFaaliyetTableData> previousCards;
  final List<int> selectedCurrentIds;
  final List<int> selectedPreviousIds;
  final Map<int, Set<int>> cardPeople;
  final bool isCustomized;

  bool get hasSelection =>
      selectedCurrentIds.isNotEmpty || selectedPreviousIds.isNotEmpty;

  Set<int> get uniqueSelectedPeople => {
        for (final id in selectedCurrentIds) ...?cardPeople[id],
        for (final id in selectedPreviousIds) ...?cardPeople[id],
      };

  List<GunlukFaaliyetTableData> get selectedSources {
    final curById = {for (final c in currentCards) c.id: c};
    final prevById = {for (final c in previousCards) c.id: c};
    return [
      for (final id in selectedCurrentIds)
        if (curById.containsKey(id)) curById[id]!,
      for (final id in selectedPreviousIds)
        if (prevById.containsKey(id)) prevById[id]!,
    ];
  }

  DailyBatchGroupPlan copyWith({
    DailyOutputGroup? group,
    List<int>? selectedCurrentIds,
    List<int>? selectedPreviousIds,
    bool? isCustomized,
  }) =>
      DailyBatchGroupPlan(
        group: group ?? this.group,
        date: date,
        currentCards: currentCards,
        previousCards: previousCards,
        selectedCurrentIds: selectedCurrentIds ?? this.selectedCurrentIds,
        selectedPreviousIds: selectedPreviousIds ?? this.selectedPreviousIds,
        cardPeople: cardPeople,
        isCustomized: isCustomized ?? this.isCustomized,
      );
}

/// Holds all day plans for one output group across a date range
/// (`[startDate .. endDate]`, inclusive).
class ArchiveRangeGroupPlan {
  const ArchiveRangeGroupPlan({
    required this.group,
    required this.startDate,
    required this.endDate,
    required this.dayPlans,
  });

  final DailyOutputGroup group;
  final String startDate;
  final String endDate;
  final List<DailyBatchGroupPlan> dayPlans;

  bool get isSingleDay => startDate == endDate;
  List<DailyBatchGroupPlan> get activeDayPlans =>
      dayPlans.where((d) => d.hasSelection).toList();
  bool get hasSelection => dayPlans.any((d) => d.hasSelection);
  int get activeDayCount => dayPlans.where((d) => d.hasSelection).length;
  int get totalCardCount => dayPlans.fold<int>(
        0,
        (sum, d) =>
            sum + d.selectedCurrentIds.length + d.selectedPreviousIds.length,
      );

  ArchiveRangeGroupPlan copyWith({
    DailyOutputGroup? group,
    List<DailyBatchGroupPlan>? dayPlans,
  }) =>
      ArchiveRangeGroupPlan(
        group: group ?? this.group,
        startDate: startDate,
        endDate: endDate,
        dayPlans: dayPlans ?? this.dayPlans,
      );
}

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
    final queryStart =
        fmt.format(DateTime(start.year, start.month, start.day - 1));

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
                  dateStr: fmt.format(d),
                  prevStr: fmt.format(DateTime(d.year, d.month, d.day - 1)),
                  group: group,
                  byDate: byDate,
                  peopleByCard: peopleByCard,
                  dutiesByCard: dutiesByCard,
                  carryoverRules: carryoverRules,
                ),
            ]),
          ),
      ];
    });
  }

  DailyBatchGroupPlan _buildSingleDayPlan({
    required String dateStr,
    required String prevStr,
    required DailyOutputGroup group,
    required Map<String, List<GunlukFaaliyetTableData>> byDate,
    required Map<int, Set<int>> peopleByCard,
    required Map<int, Set<String>> dutiesByCard,
    required Set<String> carryoverRules,
  }) {
    final currentCards = byDate[dateStr] ?? const <GunlukFaaliyetTableData>[];
    final previousCards = byDate[prevStr] ?? const <GunlukFaaliyetTableData>[];
    final cardPeople = <int, Set<int>>{
      for (final c in [...currentCards, ...previousCards])
        c.id: Set<int>.unmodifiable(peopleByCard[c.id] ?? const <int>{}),
    };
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
      selectedPreviousIds: group.includePreviousDayCarryover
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
          : const <int>[],
      cardPeople: Map.unmodifiable(cardPeople),
    );
  }

  Future<List<MilitaryRosterRow>> _buildArchiveRowsForPlan({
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
    for (var i = 0; i < orderedAssignments.length; i++) {
      final atama = orderedAssignments[i];
      final p = personnelById[atama.personelId];
      final timName = atama.gorevTimAdi ??
          squadNames[atama.gorevTimId] ??
          p?.birlik ??
          '';
      rows.add(
        MilitaryRosterRow(
          sNu: i + 1,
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

  String _displayDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    return parsed == null ? isoDate : DateFormat('dd.MM.yyyy').format(parsed);
  }

  String _sheetNameForRangeDay(String isoDate, {required bool spansMonths}) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    final dd = parsed.day.toString().padLeft(2, '0');
    if (!spansMonths) return dd;
    final mm = parsed.month.toString().padLeft(2, '0');
    return '$dd.$mm';
  }

  /// Generates multi-sheet `.xlsx` workbook(s) for a date range.
  /// - Single day (`startDate == endDate`): 1 workbook where each active group
  ///   is a separate sheet (`Heybet`, `Nöbet-...`).
  /// - Multi-day range: 1 workbook per active group where each active day is
  ///   its own sheet (`01`, `02`, ... or `01.12`, `02.12`, ... across months).
  Future<List<MonthlyBatchGeneratedFile>> generateRangeMultiSheetWorkbooks({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final activeGroups =
        rangePlans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (activeGroups.isEmpty) return const [];

    if (activeGroups.first.isSingleDay) {
      final single = await generateMultiSheetExcel(
        date: activeGroups.first.startDate,
        plans: [for (final g in activeGroups) g.dayPlans.single],
        signers: signers,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      return single == null ? const [] : [single];
    }

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};

    final workbooks = <MonthlyBatchGeneratedFile>[];
    for (final groupPlan in activeGroups) {
      final activeDays = groupPlan.activeDayPlans;
      if (activeDays.isEmpty) continue;
      final spansMonths =
          groupPlan.startDate.substring(0, 7) != groupPlan.endDate.substring(0, 7);

      final sheetDays = <MultiSheetRosterDay>[];
      var totalRows = 0;
      for (final dayPlan in activeDays) {
        final rows = await _buildArchiveRowsForPlan(
          plan: dayPlan,
          personnelById: personnelById,
          squadNames: squadNames,
          squadOrders: squadOrders,
          rankOrdered: rankOrdered,
          authorizedTeamId: authorizedTeamId,
          selectedSquadId: selectedSquadId,
        );
        if (rows.isEmpty) continue;
        totalRows += rows.length;
        final title = dayPlan.selectedSources.length == 1
            ? dayPlan.selectedSources.single.faaliyetAdi
            : groupPlan.group.name;
        sheetDays.add(
          MultiSheetRosterDay(
            sheetName: _sheetNameForRangeDay(
              dayPlan.date,
              spansMonths: spansMonths,
            ),
            faaliyetAdi: title,
            tarih: _displayDate(dayPlan.date),
            rows: rows,
            timeRange: timeRange,
          ),
        );
      }
      if (sheetDays.isEmpty) continue;

      final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
        days: sheetDays,
        mergeCells: false,
        includeSignatures: true,
        signers: signers,
      );
      final fileName = formatExportFileName(
        title: groupPlan.group.name,
        date: '${groupPlan.startDate}_${groupPlan.endDate}',
        extension: 'xlsx',
      );
      workbooks.add(
        MonthlyBatchGeneratedFile(
          date: '${groupPlan.startDate}_${groupPlan.endDate}',
          fileName: fileName,
          bytes: bytes,
          rowCount: totalRows,
          excludedByXRule: 0,
        ),
      );
    }
    return workbooks;
  }

  /// Generates one multi-sheet `.xlsx` workbook for a single day where each
  /// enabled group is a separate A4 print-ready sheet.
  Future<MonthlyBatchGeneratedFile?> generateMultiSheetExcel({
    required String date,
    required List<DailyBatchGroupPlan> plans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final active = plans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (active.isEmpty) return null;

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};
    final dateTitle = _displayDate(date);

    final sheetDays = <MultiSheetRosterDay>[];
    var totalRows = 0;
    for (final plan in active) {
      final rows = await _buildArchiveRowsForPlan(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        squadOrders: squadOrders,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      if (rows.isEmpty) continue;
      totalRows += rows.length;
      final title = plan.selectedSources.length == 1
          ? plan.selectedSources.single.faaliyetAdi
          : plan.group.name;
      sheetDays.add(
        MultiSheetRosterDay(
          sheetName: DailyOutputGroupPreferences.sheetNameFor(plan.group.name),
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          timeRange: timeRange,
        ),
      );
    }
    if (sheetDays.isEmpty) return null;

    final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
      days: sheetDays,
      mergeCells: false,
      includeSignatures: true,
      signers: signers,
    );
    return MonthlyBatchGeneratedFile(
      date: date,
      fileName: '${date}_Gunluk_Faaliyet_Ciktilari.xlsx',
      bytes: bytes,
      rowCount: totalRows,
      excludedByXRule: 0,
    );
  }

  /// Generates separate PDF or `.xlsx` files across a date range for each
  /// active group × active day.
  Future<MonthlyBatchExportResult> generateRangeSeparateFiles({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final dayPlans = <DailyBatchGroupPlan>[
      for (final gp in rangePlans)
        if (gp.group.enabled) ...gp.activeDayPlans,
    ];
    if (dayPlans.isEmpty) {
      return MonthlyBatchExportResult(
        files: const [],
        skippedDays: rangePlans.length,
        totalExcludedByXRule: 0,
      );
    }

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};

    final files = <MonthlyBatchGeneratedFile>[];
    var skipped = 0;

    for (final plan in dayPlans) {
      final rows = await _buildArchiveRowsForPlan(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        squadOrders: squadOrders,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      if (rows.isEmpty) {
        skipped++;
        continue;
      }

      final title = plan.selectedSources.length == 1
          ? plan.selectedSources.single.faaliyetAdi
          : plan.group.name;
      final dateTitle = _displayDate(plan.date);
      final ext = format == MonthlyBatchExportFormat.pdf ? 'pdf' : 'xlsx';
      final fileName = formatExportFileName(
        title: plan.group.name,
        date: plan.date,
        extension: ext,
      );
      final List<int> bytes;
      if (format == MonthlyBatchExportFormat.pdf) {
        final doc = await PdfRosterExporter.generateRosterPdf(
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          style: pdfStyle,
          includeSignatures: true,
          signers: signers,
          timeRange: timeRange,
        );
        bytes = await doc.save();
      } else {
        bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          mergeCells: false,
          includeSignatures: true,
          signers: signers,
          timeRange: timeRange,
        );
      }

      files.add(
        MonthlyBatchGeneratedFile(
          date: plan.date,
          fileName: fileName,
          bytes: bytes,
          rowCount: rows.length,
          excludedByXRule: 0,
        ),
      );
    }

    return MonthlyBatchExportResult(
      files: List.unmodifiable(files),
      skippedDays: skipped,
      totalExcludedByXRule: 0,
    );
  }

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
      generateRangeSeparateFiles(
        rangePlans: [
          for (final p in plans)
            ArchiveRangeGroupPlan(
              group: p.group,
              startDate: date,
              endDate: date,
              dayPlans: [p],
            ),
        ],
        format: format,
        signers: signers,
        pdfStyle: pdfStyle,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
}
