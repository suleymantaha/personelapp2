import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';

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
