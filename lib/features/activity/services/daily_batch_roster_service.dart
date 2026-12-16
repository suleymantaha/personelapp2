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

/// Builds and exports daily grouped rosters using the exact same master archive
/// row format used in `ActivityArchiveScreen` (`orderAssignmentsForExport` +
/// `MilitaryStructureHelper`).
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
    final day = DateFormat('yyyy-MM-dd').parseStrict(date);
    final prevDate = DateFormat('yyyy-MM-dd')
        .format(DateTime(day.year, day.month, day.day - 1));

    return db.transaction(() async {
      final activities = await (db.select(db.gunlukFaaliyetTable)
            ..where((t) => t.tarih.isIn([date, prevDate]))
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

      bool hasAccess(GunlukFaaliyetTableData card) =>
          authorizedTeamId == null && selectedSquadId == null
              ? true
              : (peopleByCard[card.id]?.isNotEmpty ?? false);

      final currentCards = [
        for (final c in activities)
          if (c.tarih == date && hasAccess(c)) c,
      ];
      final previousCards = [
        for (final c in activities)
          if (c.tarih == prevDate && hasAccess(c)) c,
      ];

      final cardPeople = <int, Set<int>>{
        for (final c in [...currentCards, ...previousCards])
          c.id: Set<int>.unmodifiable(peopleByCard[c.id] ?? const <int>{}),
      };

      return [
        for (final group in groups)
          DailyBatchGroupPlan(
            group: group,
            date: date,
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
                            assignmentDuties:
                                dutiesByCard[c.id] ?? const <String>{},
                            rules: carryoverRules,
                          ))
                        c.id,
                  ]
                : const <int>[],
            cardPeople: Map.unmodifiable(cardPeople),
          ),
      ];
    });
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

  /// Generates one multi-sheet `.xlsx` workbook where each enabled group is a
  /// separate A4 print-ready sheet in the daily archive format.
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
      sheetDays.add(
        MultiSheetRosterDay(
          sheetName: DailyOutputGroupPreferences.sheetNameFor(plan.group.name),
          faaliyetAdi: plan.group.name,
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

  /// Generates one separate PDF or `.xlsx` file per enabled group in the daily
  /// archive format.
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
  }) async {
    final active = plans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (active.isEmpty) {
      return MonthlyBatchExportResult(
        files: const [],
        skippedDays: plans.length,
        totalExcludedByXRule: 0,
      );
    }

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};
    final dateTitle = _displayDate(date);

    final files = <MonthlyBatchGeneratedFile>[];
    var skipped = plans.length - active.length;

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
      if (rows.isEmpty) {
        skipped++;
        continue;
      }

      final ext = format == MonthlyBatchExportFormat.pdf ? 'pdf' : 'xlsx';
      final fileName = formatExportFileName(
        title: plan.group.name,
        date: date,
        extension: ext,
      );
      final List<int> bytes;
      if (format == MonthlyBatchExportFormat.pdf) {
        final doc = await PdfRosterExporter.generateRosterPdf(
          faaliyetAdi: plan.group.name,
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
          faaliyetAdi: plan.group.name,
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
          date: date,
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
}
