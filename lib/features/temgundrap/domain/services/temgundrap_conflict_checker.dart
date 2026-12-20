import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

enum TemgundrapConflictKind { commander, vehicle }

class TemgundrapConflict {
  const TemgundrapConflict({
    required this.kind,
    required this.label,
    required this.otherIndex,
    required this.otherOperation,
  });

  final TemgundrapConflictKind kind;
  final String label;

  /// 0-based index of the conflicting operation in the inspected list.
  final int otherIndex;
  final TemgundrapOperation otherOperation;
}

class TemgundrapConflictChecker {
  const TemgundrapConflictChecker._();

  static String _normKey(String value) => TurkishStringNormalizer.toUpperTr(
        value.trim().replaceAll(RegExp(r'\s+'), ' '),
      );

  static String _plateKey(String value) => TurkishStringNormalizer.toUpperTr(
        value.replaceAll(RegExp(r'\s+'), ''),
      );

  static bool rangesOverlap(
    DateTime startA,
    DateTime endA,
    DateTime startB,
    DateTime endB,
  ) =>
      startA.isBefore(endB) && endA.isAfter(startB);

  /// Finds commander and vehicle plate time-overlap conflicts for [candidate]
  /// against [existing]. If [excludeId] or [excludeIndex] is provided, that
  /// entry is skipped (useful when editing an existing operation).
  static List<TemgundrapConflict> check({
    required TemgundrapOperation candidate,
    required List<TemgundrapOperation> existing,
    String? excludeId,
    int? excludeIndex,
  }) {
    final conflicts = <TemgundrapConflict>[];
    final candCommander = _normKey(candidate.commander.name);
    final candPlates = candidate.vehicles
        .map((v) => _plateKey(v.plate))
        .where((p) => p.isNotEmpty)
        .toSet();

    for (var i = 0; i < existing.length; i++) {
      if (excludeIndex != null && i == excludeIndex) continue;
      final other = existing[i];
      if (excludeId != null && other.id == excludeId) continue;

      if (!rangesOverlap(
        candidate.startAt,
        candidate.endAt,
        other.startAt,
        other.endAt,
      )) {
        continue;
      }

      if (candCommander.isNotEmpty &&
          candCommander == _normKey(other.commander.name)) {
        conflicts.add(
          TemgundrapConflict(
            kind: TemgundrapConflictKind.commander,
            label: other.commander.name.trim(),
            otherIndex: i,
            otherOperation: other,
          ),
        );
      }

      if (candPlates.isNotEmpty) {
        final otherPlates = <String, String>{
          for (final v in other.vehicles)
            if (_plateKey(v.plate).isNotEmpty) _plateKey(v.plate): v.plate.trim(),
        };
        for (final plateKey in candPlates) {
          final original = otherPlates[plateKey];
          if (original != null) {
            conflicts.add(
              TemgundrapConflict(
                kind: TemgundrapConflictKind.vehicle,
                label: original,
                otherIndex: i,
                otherOperation: other,
              ),
            );
          }
        }
      }
    }

    return conflicts;
  }

  /// Returns a map from 0-based operation index to its conflicts within [operations].
  static Map<int, List<TemgundrapConflict>> checkAll(
    List<TemgundrapOperation> operations,
  ) {
    final result = <int, List<TemgundrapConflict>>{};
    for (var i = 0; i < operations.length; i++) {
      final found = check(
        candidate: operations[i],
        existing: operations,
        excludeIndex: i,
      );
      if (found.isNotEmpty) {
        result[i] = found;
      }
    }
    return result;
  }
}
