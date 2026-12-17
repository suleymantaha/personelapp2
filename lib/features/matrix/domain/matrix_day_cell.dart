import 'package:personelapp2/features/activity/domain/conflict_checker.dart';

class MatrixDayEntry {
  const MatrixDayEntry({
    required this.activityId,
    required this.activityName,
    required this.duty,
    required this.assignmentStatus,
    required this.sourceDate,
    required this.isContinuationDay,
    this.assignmentId,
    this.note,
    this.taskTeamId,
  });

  final int activityId;
  final int? assignmentId;
  final String activityName;
  final String duty;
  final String assignmentStatus;
  final String sourceDate;
  final bool isContinuationDay;
  final String? note;
  final int? taskTeamId;

  bool get isPending => assignmentStatus == AssignmentStatus.beklemede;
}

class MatrixDayCell {
  const MatrixDayCell({
    required this.displayCode,
    required this.entries,
    required this.hasConflict,
  });

  final String displayCode;
  final List<MatrixDayEntry> entries;
  final bool hasConflict;

  factory MatrixDayCell.fromEntries(List<MatrixDayEntry> entries) {
    if (entries.isEmpty) {
      return const MatrixDayCell(
        displayCode: '-',
        entries: <MatrixDayEntry>[],
        hasConflict: false,
      );
    }
    final sorted = List<MatrixDayEntry>.from(entries)
      ..sort((a, b) {
        final statusA = _statusWeight(a.assignmentStatus);
        final statusB = _statusWeight(b.assignmentStatus);
        if (statusA != statusB) return statusA.compareTo(statusB);
        final opA = DutyOrLeaveType.isOperationalDuty(a.duty) ? 0 : 1;
        final opB = DutyOrLeaveType.isOperationalDuty(b.duty) ? 0 : 1;
        if (opA != opB) return opA.compareTo(opB);
        return a.activityId.compareTo(b.activityId);
      });
    final approved = sorted.where(
      (entry) => entry.assignmentStatus == AssignmentStatus.onaylandi,
    );
    final displayEntry = approved.firstOrNull ?? sorted.first;
    return MatrixDayCell(
      displayCode: _codeForEntry(displayEntry),
      entries: List.unmodifiable(sorted),
      hasConflict: sorted.length > 1 || sorted.any((entry) => entry.isPending),
    );
  }

  static int _statusWeight(String status) =>
      status == AssignmentStatus.onaylandi ? 0 : 1;

  static String codeForDuty(String duty, {required bool isPending}) {
    if (isPending) return 'B';
    final normalized = duty
        .toUpperCase()
        .replaceAll('İ', 'I')
        .replaceAll('Ş', 'S')
        .trim();
    if (normalized.contains('IZIN')) return 'İZ';
    if (normalized.contains('ISTIRAHAT')) return 'İST';
    if (normalized.contains('RAPOR')) return 'RAP';
    if (normalized.contains('SEVK')) return 'SVK';
    return 'X';
  }

  static String _codeForEntry(MatrixDayEntry entry) =>
      codeForDuty(entry.duty, isPending: entry.isPending);
}
