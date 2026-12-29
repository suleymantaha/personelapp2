import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapScheduleShifter {
  const TemgundrapScheduleShifter._();

  static int _idSeq = 0;

  static String nextOperationId({String prefix = 'op'}) {
    _idSeq++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idSeq';
  }

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Shifts [origStart] and [origEnd] so the operation starts on [targetDate],
  /// preserving time-of-day and multi-day span (e.g. +1 day overnight duties).
  static ({DateTime startAt, DateTime endAt}) shiftWindow({
    required DateTime origStart,
    required DateTime origEnd,
    required DateTime targetDate,
  }) {
    final baseDay = dateOnly(origStart);
    final endDay = dateOnly(origEnd);
    final rawSpan = DateTime.utc(endDay.year, endDay.month, endDay.day)
        .difference(DateTime.utc(baseDay.year, baseDay.month, baseDay.day))
        .inDays;
    final daySpan = rawSpan < 0 ? 0 : rawSpan;
    final targetDay = dateOnly(targetDate);

    final newStart = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      origStart.hour,
      origStart.minute,
    );
    var newEnd = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day + daySpan,
      origEnd.hour,
      origEnd.minute,
    );
    if (!newEnd.isAfter(newStart)) {
      newEnd = newStart.add(const Duration(hours: 1));
    }
    return (startAt: newStart, endAt: newEnd);
  }

  static TemgundrapOperation shiftToDate(
    TemgundrapOperation source,
    DateTime targetDate, {
    String? newId,
  }) {
    final window = shiftWindow(
      origStart: source.startAt,
      origEnd: source.endAt,
      targetDate: targetDate,
    );
    return TemgundrapOperation(
      id: newId ?? nextOperationId(prefix: 'shift'),
      issuingUnit: source.issuingUnit,
      operationArea: source.operationArea,
      commander: source.commander,
      strength: source.strength,
      vehicles: List<TemgundrapVehicleAssignment>.unmodifiable(source.vehicles),
      startAt: window.startAt,
      endAt: window.endAt,
      purpose: source.purpose,
      description: source.description,
    );
  }

  static List<TemgundrapOperation> shiftAllToDate(
    Iterable<TemgundrapOperation> sources,
    DateTime targetDate,
  ) =>
      sources.map((op) => shiftToDate(op, targetDate)).toList();

  static TemgundrapOperation duplicate(TemgundrapOperation source) =>
      TemgundrapOperation(
        id: nextOperationId(prefix: 'dup'),
        issuingUnit: source.issuingUnit,
        operationArea: source.operationArea,
        commander: source.commander,
        strength: source.strength,
        vehicles: List<TemgundrapVehicleAssignment>.unmodifiable(source.vehicles),
        startAt: source.startAt,
        endAt: source.endAt,
        purpose: source.purpose,
        description: source.description,
      );

  /// Parses military compact time strings like `0700`, `7:30`, `07.30` into
  /// `(hour, minute)`. Returns `null` if invalid.
  static ({int hour, int minute})? parseCompactTime(String input) {
    final cleaned = input.trim();
    if (cleaned.isEmpty) return null;
    final digitsOnly = RegExp(r'^\d{3,4}$');
    final separated = RegExp(r'^(\d{1,2})[:.](\d{2})$');

    int? hour;
    int? minute;
    if (digitsOnly.hasMatch(cleaned)) {
      final padded = cleaned.padLeft(4, '0');
      hour = int.tryParse(padded.substring(0, 2));
      minute = int.tryParse(padded.substring(2, 4));
    } else {
      final match = separated.firstMatch(cleaned);
      if (match != null) {
        hour = int.tryParse(match.group(1)!);
        minute = int.tryParse(match.group(2)!);
      }
    }

    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return (hour: hour, minute: minute);
  }
}
