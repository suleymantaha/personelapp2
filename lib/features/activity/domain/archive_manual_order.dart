import 'package:personelapp2/core/database/database.dart';

/// Sorts [activities] using the saved [manualOrder] for the active date.
/// Cards never moved keep their default position at the top.
List<GunlukFaaliyetTableData> applyActivityManualOrder(
  List<GunlukFaaliyetTableData> activities,
  List<int> manualOrder,
) {
  if (manualOrder.isEmpty) return activities;
  final positions = <int, int>{
    for (var i = 0; i < manualOrder.length; i++) manualOrder[i]: i,
  };
  final ordered = List<GunlukFaaliyetTableData>.from(activities);
  for (var i = 0; i < ordered.length; i++) {
    positions.putIfAbsent(ordered[i].id, () => -ordered.length + i);
  }
  ordered.sort((a, b) => positions[a.id]!.compareTo(positions[b.id]!));
  return ordered;
}

/// Returns the new ordered list of activity IDs after moving [oldIndex] to [newIndex].
List<int> reorderActivityIds(
  List<GunlukFaaliyetTableData> activities,
  int oldIndex,
  int newIndex,
) {
  final reordered = List<GunlukFaaliyetTableData>.from(activities);
  reordered.insert(newIndex, reordered.removeAt(oldIndex));
  return reordered.map((activity) => activity.id).toList();
}
