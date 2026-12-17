import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/combined_heybet_excel_service.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_matrix_x_rule.dart';
import 'package:personelapp2/features/activity/services/roster_rank_order.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

class MonthlyBatchDayPlan {
  const MonthlyBatchDayPlan({
    required this.date,
    required this.currentCards,
    required this.previousCards,
    required this.selectedCurrentIds,
    required this.selectedPreviousIds,
    required this.cardPeople,
    this.isCustomized = false,
  });

  final String date;
  final List<GunlukFaaliyetTableData> currentCards;
  final List<GunlukFaaliyetTableData> previousCards;
  final List<int> selectedCurrentIds;
  final List<int> selectedPreviousIds;
  final Map<int, Set<int>> cardPeople;
  final bool isCustomized;

  int get dayNumber => DateTime.parse(date).day;
  bool get hasSelection =>
      selectedCurrentIds.isNotEmpty || selectedPreviousIds.isNotEmpty;
  bool get hasAnyCards => currentCards.isNotEmpty || previousCards.isNotEmpty;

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

  MonthlyBatchDayPlan copyWith({
    List<int>? selectedCurrentIds,
    List<int>? selectedPreviousIds,
    bool? isCustomized,
  }) =>
      MonthlyBatchDayPlan(
        date: date,
        currentCards: currentCards,
        previousCards: previousCards,
        selectedCurrentIds: selectedCurrentIds ?? this.selectedCurrentIds,
        selectedPreviousIds: selectedPreviousIds ?? this.selectedPreviousIds,
        cardPeople: cardPeople,
        isCustomized: isCustomized ?? this.isCustomized,
      );
}

class MonthlyBatchDayBuildResult {
  const MonthlyBatchDayBuildResult({
    required this.date,
    required this.rows,
    required this.excludedByXRule,
  });

  final String date;
  final List<MilitaryRosterRow> rows;
  final int excludedByXRule;
}

class MonthlyBatchRosterService {
  const MonthlyBatchRosterService(this.db);
  final AppDatabase db;

  Future<List<MonthlyBatchDayPlan>> buildMonthPlan({
    required int year,
    required int month,
    required Set<String> carryoverRules,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final fmt = DateFormat('yyyy-MM-dd');
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final prevMonthLastDay = DateTime(year, month, 0);
    final startStr = fmt.format(prevMonthLastDay);
    final endStr = fmt.format(DateTime(year, month, daysInMonth));

    return db.transaction(() async {
      final activities = await (db.select(db.gunlukFaaliyetTable)
            ..where(
              (t) =>
                  t.tarih.isBiggerOrEqualValue(startStr) &
                  t.tarih.isSmallerOrEqualValue(endStr),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

      final activityIds = activities.map((a) => a.id).toList();
      final assignments = activityIds.isEmpty
          ? const <FaaliyetPersonelAtamaTableData>[]
          : await (db.select(db.faaliyetPersonelAtamaTable)
                ..where((a) => a.faaliyetId.isIn(activityIds)))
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

      final plans = <MonthlyBatchDayPlan>[];
      for (var day = 1; day <= daysInMonth; day++) {
        final dateObj = DateTime(year, month, day);
        final dateStr = fmt.format(dateObj);
        final prevStr = fmt.format(DateTime(year, month, day - 1));
        final currentCards = byDate[dateStr] ?? const <GunlukFaaliyetTableData>[];
        final previousCards = byDate[prevStr] ?? const <GunlukFaaliyetTableData>[];

        final selectedCurrent = [
          for (final c in currentCards)
            if ((peopleByCard[c.id]?.isNotEmpty ?? false)) c.id,
        ];
        final selectedPrevious = [
          for (final c in previousCards)
            if ((peopleByCard[c.id]?.isNotEmpty ?? false) &&
                CarryoverDutyPreferences.matchesCard(
                  cardName: c.faaliyetAdi,
                  assignmentDuties: dutiesByCard[c.id] ?? const <String>{},
                  rules: carryoverRules,
                ))
              c.id,
        ];

        final cardPeople = <int, Set<int>>{
          for (final c in [...currentCards, ...previousCards])
            c.id: Set<int>.unmodifiable(peopleByCard[c.id] ?? const <int>{}),
        };

        plans.add(
          MonthlyBatchDayPlan(
            date: dateStr,
            currentCards: List.unmodifiable(currentCards),
            previousCards: List.unmodifiable(previousCards),
            selectedCurrentIds: selectedCurrent,
            selectedPreviousIds: selectedPrevious,
            cardPeople: Map.unmodifiable(cardPeople),
          ),
        );
      }
      return plans;
    });
  }

  Future<MonthlyBatchDayBuildResult> buildDayRows({
    required MonthlyBatchDayPlan plan,
    required Map<int, PersonelTableData> personnelById,
    required Map<int, String> squadNames,
    Map<int, Map<int, MatrixDayCell>>? matrixData,
    bool applyXRule = false,
    bool rankOrdered = false,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final sources = plan.selectedSources;
    if (sources.isEmpty) {
      return MonthlyBatchDayBuildResult(
        date: plan.date,
        rows: const [],
        excludedByXRule: 0,
      );
    }
    final rawRows = await CombinedHeybetExcelService(db).buildSelected(
      date: plan.date,
      sources: sources,
      personnelById: personnelById,
      squadNames: squadNames,
      authorizedTeamId: authorizedTeamId,
      selectedSquadId: selectedSquadId,
    );
    if (applyXRule) {
      if (matrixData == null) {
        throw StateError('Matrix data is required when applyXRule is enabled');
      }
      final result = applyRosterMatrixXRule(
        rawRows,
        matrixData,
        throughDay: plan.dayNumber,
        rankOrdered: rankOrdered,
      );
      return MonthlyBatchDayBuildResult(
        date: plan.date,
        rows: result.rows,
        excludedByXRule: result.excludedCount,
      );
    }
    final ordered = rankOrdered ? rankOrderedRosterRows(rawRows) : rawRows;
    return MonthlyBatchDayBuildResult(
      date: plan.date,
      rows: ordered,
      excludedByXRule: 0,
    );
  }
}
