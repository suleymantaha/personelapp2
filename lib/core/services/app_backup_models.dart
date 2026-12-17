import 'package:personelapp2/core/database/database.dart';

class AppBackupPreview {
  const AppBackupPreview({
    required this.exportedAt,
    required this.personnelCount,
    required this.activityCount,
    required this.assignmentCount,
    required this.temgundrapDocumentCount,
    this.legacy = false,
  });

  final DateTime exportedAt;
  final int personnelCount;
  final int activityCount;
  final int assignmentCount;
  final int temgundrapDocumentCount;
  final bool legacy;
}

class AppBackupRestoreResult {
  const AppBackupRestoreResult({
    required this.legacy,
    required this.importedPersonnel,
    this.importedActivities = 0,
    this.importedTemgundrapDocuments = 0,
  });

  final bool legacy;
  final int importedPersonnel;
  final int importedActivities;
  final int importedTemgundrapDocuments;
}

class ParsedAppBackup {
  const ParsedAppBackup({
    required this.users,
    required this.squads,
    required this.personnel,
    required this.activities,
    required this.assignments,
    required this.reports,
    required this.membershipHistory,
    required this.aliases,
    required this.bulkImportHistory,
    required this.preferences,
    required this.preview,
  });

  final List<KullaniciTableData> users;
  final List<TimTableData> squads;
  final List<PersonelTableData> personnel;
  final List<GunlukFaaliyetTableData> activities;
  final List<FaaliyetPersonelAtamaTableData> assignments;
  final List<RaporKayitTableData> reports;
  final List<TimUyelikGecmisiTableData> membershipHistory;
  final List<PersonelIsimTakmaAdTableData> aliases;
  final List<TopluAktarimGecmisiTableData> bulkImportHistory;
  final Map<String, Object?> preferences;
  final AppBackupPreview preview;
}
