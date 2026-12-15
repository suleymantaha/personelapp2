import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

enum ActivityDateChangeStatus {
  success,
  unchanged,
  activityNotFound,
  invalidDate,
}

class ActivityDateChangePreview {
  const ActivityDateChangePreview({
    required this.status,
    required this.oldDate,
    required this.newDate,
    required this.assignmentCount,
    required this.pendingAssignmentCount,
    this.teamConfirmationPersonnelIds = const {},
    this.assignmentSnapshot = const [],
  });
  final ActivityDateChangeStatus status;
  final String oldDate;
  final String newDate;
  final int assignmentCount;
  final int pendingAssignmentCount;
  final Set<int> teamConfirmationPersonnelIds;
  final List<FaaliyetPersonelAtamaTableData> assignmentSnapshot;
  bool get canChange =>
      status == ActivityDateChangeStatus.success ||
      status == ActivityDateChangeStatus.unchanged;
}

class ActivityDateChangeResult extends ActivityDateChangePreview {
  const ActivityDateChangeResult({
    required super.status,
    required super.oldDate,
    required super.newDate,
    required super.assignmentCount,
    required super.pendingAssignmentCount,
    super.teamConfirmationPersonnelIds,
    super.assignmentSnapshot,
  });
}

class ApprovalResult {
  const ApprovalResult({
    required this.approvedCount,
    required this.blockedCount,
    this.conflictDescriptions = const [],
  });
  final int approvedCount;
  final int blockedCount;
  final List<String> conflictDescriptions;
  bool get isFullyApproved => blockedCount == 0;
}

class ExistingActivityMatch {
  const ExistingActivityMatch({
    required this.activity,
    required this.newPersonnelCount,
    required this.unchangedPersonnelCount,
    required this.differentPersonnelCount,
  });
  final GunlukFaaliyetTableData activity;
  final int newPersonnelCount;
  final int unchangedPersonnelCount;
  final int differentPersonnelCount;
}

class ActivityMergeResult {
  const ActivityMergeResult({
    required this.activityId,
    required this.addedCount,
    required this.updatedCount,
    required this.skippedCount,
    this.unchangedCount = 0,
    this.conflictSkippedCount = 0,
    this.skippedPersonnelIds = const [],
  });
  final int activityId;
  final int addedCount;
  final int updatedCount;
  final int skippedCount;
  final int unchangedCount;
  final int conflictSkippedCount;
  final List<int> skippedPersonnelIds;
}

enum ActivityImportStatus { added, alreadyAssigned, conflict }

class ActivityImportOutcome {
  const ActivityImportOutcome({
    required this.personnelId,
    required this.name,
    required this.rank,
    required this.activityName,
    required this.date,
    required this.duty,
    required this.status,
    this.existingDescription,
  });
  final int personnelId;
  final String name;
  final String rank;
  final String activityName;
  final String date;
  final String duty;
  final ActivityImportStatus status;
  final String? existingDescription;
}

class ActivityBatchCreateResult {
  const ActivityBatchCreateResult({
    required this.activityIds,
    required this.addedAssignmentCount,
    required this.alreadyAssignedCount,
    required this.skippedAssignmentCount,
    this.outcomes = const [],
    this.conflictDescriptions = const [],
  });
  final List<int> activityIds;
  final int addedAssignmentCount;
  final int alreadyAssignedCount;
  final int skippedAssignmentCount;
  final List<ActivityImportOutcome> outcomes;
  final List<String> conflictDescriptions;
}

class ActivityAssignmentPreview {
  const ActivityAssignmentPreview({
    required this.items,
    required this.squadNames,
  });
  final List<ActivityAssignmentPreviewItem> items;
  final Map<int, String> squadNames;
  int get warningCount => items.where((item) => item.hasConflict).length;
  int get squadCount => items.map((item) => item.squadId).toSet().length;
}

class ActivityAssignmentPreviewItem {
  const ActivityAssignmentPreviewItem({
    required this.personnelId,
    required this.name,
    required this.rank,
    required this.squadId,
    required this.duty,
    required this.expectedStatus,
    required this.hasConflict,
    this.note,
  });
  final int personnelId;
  final String name;
  final String rank;
  final int? squadId;
  final String duty;
  final String? note;
  final String expectedStatus;
  final bool hasConflict;
}

class ActivityAssignmentBatchResult {
  const ActivityAssignmentBatchResult({
    required this.addedCount,
    required this.alreadyAssignedCount,
    required this.conflictSkippedCount,
    this.outcomes = const [],
    this.conflictDescriptions = const [],
  });
  final int addedCount;
  final int alreadyAssignedCount;
  final int conflictSkippedCount;
  final List<ActivityImportOutcome> outcomes;
  final List<String> conflictDescriptions;
}

class AssignmentConflictException implements Exception {
  const AssignmentConflictException(
    this.message, {
    this.code,
    this.date,
    this.personnelId,
  });

  final String message;
  final String? code;
  final String? date;
  final int? personnelId;

  String localizedMessage(AppLocalizations l10n) {
    switch (code) {
      case 'has_record':
        return l10n.assignmentConflictHasRecord(date ?? '');
      case 'has_duty_or_record':
        return l10n.assignmentConflictHasDutyOrRecord(date ?? '');
      case 'date_change_conflict':
        return l10n.assignmentConflictDateChange(date ?? '');
      case 'report_conflict':
        return l10n.assignmentConflictReport(date ?? '');
      case 'already_assigned':
        return l10n.transferPersonnelAlreadyInTarget;
      default:
        return message;
    }
  }

  @override
  String toString() => message;
}

class SquadTransferResult {
  const SquadTransferResult({
    required this.movedCount,
    required this.skippedCount,
    required this.skippedPersonnelIds,
  });
  final int movedCount;
  final int skippedCount;
  final List<int> skippedPersonnelIds;
  bool get isComplete => skippedCount == 0;
}

class PersonnelTransferResult {
  const PersonnelTransferResult({
    required this.moved,
    this.reason,
    this.reasonCode,
  });

  final bool moved;
  final String? reason;
  final String? reasonCode;

  String? localizedReason(AppLocalizations l10n) {
    if (reasonCode == 'already_in_target') {
      return l10n.transferPersonnelAlreadyInTarget;
    }
    return reason;
  }
}
