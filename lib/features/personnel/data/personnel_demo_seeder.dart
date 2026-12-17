import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class PersonnelDemoSeeder {
  const PersonnelDemoSeeder(this.db);

  final AppDatabase db;

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(const Locale('tr'));

  static const _firstNames = [
    'Ahmet',
    'Mehmet',
    'Mustafa',
    'Ali',
    'Hüseyin',
    'Hasan',
    'İbrahim',
    'İsmail',
    'Osman',
    'Murat',
    'Ömer',
    'Yusuf',
    'Emre',
    'Burak',
    'Hakan',
    'Serkan',
    'Fatih',
    'Gökhan',
    'Yasin',
    'Bilal',
    'Kaan',
    'Oguz',
    'Eren',
    'Tolga',
  ];

  static const _lastNames = [
    'YILMAZ',
    'KAYA',
    'DEMİR',
    'ÇELİK',
    'ŞAHİN',
    'YILDIZ',
    'YILDIRIM',
    'ÖZTÜRK',
    'AYDIN',
    'ÖZDEMİR',
    'ARSLAN',
    'DOĞAN',
    'KILIÇ',
    'ASLAN',
    'ÇETİN',
    'KOÇ',
    'KURT',
    'ÖZKAN',
    'ŞEN',
  ];

  static const _ranks = [
    'J.Asb.Kd.Bçvş.',
    'J.Asb.Bçvş.',
    'J.Asb.Kd.Üçvş.',
    'J.Asb.Üçvş.',
    'J.Asb.Kd.Çvş.',
    'Uzm.J.VII.Kad.Kıd.Çvş.',
    'J.Uzm.Çvş.',
    'J.Uzm.Onb.',
  ];

  /// Seed test personnel (e.g. 10 per squad) for trial/testing purposes.
  Future<int> seedTestPersonnelPerSquad({int countPerSquad = 10}) async {
    if (!kDebugMode) {
      throw StateError(_l10n.personnelSeedDebugOnlyError);
    }
    final squads = await db.select(db.timTable).get();
    if (squads.isEmpty) return 0;

    final today = DateTime.now().toIso8601String().split('T').first;
    var insertedCount = 0;

    await db.transaction(() async {
      final existingDemo = await (db.select(db.personelTable)
            ..where((p) => p.isDemo.equals(true)))
          .get();
      final demoKeys =
          existingDemo.map((p) => '${p.timId}|${p.adSoyad}').toSet();
      var nameIdx = 0;
      for (final squad in squads) {
        final toInsert = <PersonelTableCompanion>[];
        for (var i = 1; i <= countPerSquad; i++) {
          final fName = _firstNames[nameIdx % _firstNames.length];
          final lName = _lastNames[(nameIdx * 3) % _lastNames.length];
          final rank = _ranks[i % _ranks.length];
          nameIdx++;

          if (!demoKeys.add('${squad.id}|$fName $lName')) continue;
          toInsert.add(
            PersonelTableCompanion.insert(
              adSoyad: '$fName $lName',
              isDemo: const Value(true),
              rutbe: rank,
              birlik: MilitaryStructureHelper.getOfficialBirlikName(
                squad.timAdi,
              ),
              timId: Value(squad.id),
              kayitTarihi: today,
            ),
          );
        }
        await db.batch((b) => b.insertAll(db.personelTable, toInsert));
        insertedCount += toInsert.length;
      }
    });

    return insertedCount;
  }

  /// Only explicitly marked demo personnel may be permanently removed here.
  Future<int> deleteAllDemoPersonnel() async {
    if (!kDebugMode) {
      throw StateError(_l10n.personnelClearDemoDebugOnlyError);
    }
    return db.transaction(() async {
      final demo = await (db.select(db.personelTable)
            ..where((p) => p.isDemo.equals(true)))
          .get();
      final ids = demo.map((p) => p.id).toList();
      if (ids.isEmpty) return 0;
      await (db.delete(db.timUyelikGecmisiTable)
            ..where((h) => h.personelId.isIn(ids)))
          .go();
      return (db.delete(db.personelTable)..where((p) => p.id.isIn(ids))).go();
    });
  }
}
