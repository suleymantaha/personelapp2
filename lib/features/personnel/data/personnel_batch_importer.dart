import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/personnel/domain/personnel_import_models.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

typedef UpdatePersonnelCallback = Future<bool> Function(
  PersonelTableData data, {
  String? tarih,
});

class PersonnelBatchImporter {
  const PersonnelBatchImporter(this.db);

  final AppDatabase db;

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  Future<PersonnelImportResult> importBatch(
    List<PersonnelImportEntry> entries, {
    required String kayitTarihi,
    required UpdatePersonnelCallback updatePersonnel,
  }) async {
    return db.transaction(() async {
      final existing = await (db.select(db.personelTable)
            ..where((p) => p.isDemo.equals(false)))
          .get();
      final knownKeys = existing
          .map(
            (person) => personnelImportKey(
              name: person.adSoyad,
              rank: person.rutbe,
              unit: person.birlik,
              teamId: person.timId,
            ),
          )
          .toSet();
      var addedCount = 0;
      var skippedCount = 0;
      var updatedCount = 0;

      for (final entry in entries) {
        final name = entry.adSoyad.trim();
        final rank = normalizeRank(entry.rutbe.trim());
        final key = personnelImportKey(
          name: name,
          rank: rank,
          unit: entry.birlik,
          teamId: entry.timId,
        );
        if (name.isEmpty || entry.skip) {
          skippedCount++;
          continue;
        }
        if (entry.existingPersonnelId != null) {
          final current = await (db.select(db.personelTable)
                ..where(
                  (p) => p.id.equals(entry.existingPersonnelId!),
                ))
              .getSingleOrNull();
          if (current == null || current.isDemo) {
            throw ArgumentError(_l10n.personnelUpdateTargetNotFoundError);
          }
          await updatePersonnel(
            current.copyWith(
              adSoyad: name,
              rutbe: rank.isEmpty ? kDefaultRank : rank,
              birlik: entry.birlik.trim().isEmpty
                  ? MilitaryStructureHelper.defaultUnit
                  : entry.birlik.trim(),
              timId: Value(entry.timId),
            ),
            tarih: kayitTarihi,
          );
          existing.removeWhere((p) => p.id == current.id);
          existing.add(
            await (db.select(db.personelTable)
                  ..where((p) => p.id.equals(current.id)))
                .getSingle(),
          );
          knownKeys
            ..clear()
            ..addAll(
              existing.map(
                (p) => personnelImportKey(
                  name: p.adSoyad,
                  rank: p.rutbe,
                  unit: p.birlik,
                  teamId: p.timId,
                ),
              ),
            );
          updatedCount++;
          continue;
        }
        final resolvedUnit = entry.birlik.trim().isEmpty
            ? MilitaryStructureHelper.defaultUnit
            : entry.birlik.trim();
        if (!entry.allowDuplicate &&
            !knownKeys.contains(key) &&
            existing.any(
              (p) =>
                  BulkImportLearningService.normalizeName(p.adSoyad) ==
                      BulkImportLearningService.normalizeName(name) &&
                  p.timId == entry.timId &&
                  (entry.timId != null || p.birlik.trim() == resolvedUnit),
            )) {
          throw ArgumentError(_l10n.personnelDuplicateSameNameError);
        }
        if (!entry.allowDuplicate && knownKeys.contains(key)) {
          skippedCount++;
          continue;
        }

        final newId = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: name,
                rutbe: rank.isEmpty ? kDefaultRank : rank,
                birlik: entry.birlik.trim().isEmpty
                    ? MilitaryStructureHelper.defaultUnit
                    : entry.birlik.trim(),
                timId: Value(entry.timId),
                kayitTarihi: kayitTarihi,
              ),
            );
        await db.into(db.timUyelikGecmisiTable).insert(
              TimUyelikGecmisiTableCompanion.insert(
                personelId: newId,
                timId: Value(entry.timId),
                tarih: kayitTarihi,
                islem: entry.timId == null ? 'çıkarıldı' : 'eklendi',
              ),
            );
        knownKeys.add(key);
        existing.add(
          await (db.select(db.personelTable)..where((p) => p.id.equals(newId)))
              .getSingle(),
        );
        addedCount++;
      }

      return PersonnelImportResult(
        addedCount: addedCount,
        skippedCount: skippedCount,
        updatedCount: updatedCount,
      );
    });
  }
}
