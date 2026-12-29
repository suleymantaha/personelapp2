import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';

abstract final class MatrixCellCode {
  static const duty = 'X';
  static const pending = 'B';
  static const leave = 'İZ';
  static const rest = 'İST';
  static const report = 'RAP';
  static const referral = 'SVK';
  static const empty = '-';
}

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

  /// Only real daily activity entries (`activityId > 0`) can be dragged.
  bool get hasDraggableActivity => entries.any((e) => e.activityId > 0);

  /// Only real assignment rows (`assignmentId != null`) can be batch-removed.
  bool get hasRemovableAssignment => entries.any((e) => e.assignmentId != null);

  factory MatrixDayCell.fromEntries(List<MatrixDayEntry> entries) {
    if (entries.isEmpty) {
      return const MatrixDayCell(
        displayCode: MatrixCellCode.empty,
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
    if (isPending) return MatrixCellCode.pending;
    final normalized = TurkishStringNormalizer.toUpperDotless(duty)
        .replaceAll('Ş', 'S')
        .trim();
    if (normalized.isEmpty) return MatrixCellCode.empty;
    if (normalized.contains('IZIN')) return MatrixCellCode.leave;
    if (normalized.contains('ISTIRAHAT')) return MatrixCellCode.rest;
    if (normalized.contains('RAPOR')) return MatrixCellCode.report;
    if (normalized.contains('SEVK')) return MatrixCellCode.referral;
    return MatrixCellCode.duty;
  }

  static String statusColorKey(MatrixDayCell? cell) {
    if (cell == null) return '';
    return switch (cell.displayCode) {
      MatrixCellCode.pending => AssignmentStatus.beklemede,
      MatrixCellCode.duty => DutyOrLeaveType.gorevli,
      MatrixCellCode.leave => DutyOrLeaveType.izinli,
      MatrixCellCode.rest => DutyOrLeaveType.istirahatli,
      MatrixCellCode.report => DutyOrLeaveType.raporlu,
      MatrixCellCode.referral => DutyOrLeaveType.sevk,
      _ => '',
    };
  }

  static String _codeForEntry(MatrixDayEntry entry) =>
      codeForDuty(entry.duty, isPending: entry.isPending);
}
