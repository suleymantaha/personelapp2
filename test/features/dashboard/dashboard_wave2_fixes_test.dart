import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/auth/domain/user_session.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/dashboard/data/dashboard_overview_loader.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';

void main() {
  group('DashboardOverviewLoader team-scope & activeCardCount', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'non-admin commander does not see other teams cards as 0-personnel items',
      () async {
        final teamA = await db.into(db.timTable).insert(
              TimTableCompanion.insert(
                timAdi: '1-A Timi',
                olusturmaTarihi: '2026-01-01',
              ),
            );
        final teamB = await db.into(db.timTable).insert(
              TimTableCompanion.insert(
                timAdi: '2-A Timi',
                olusturmaTarihi: '2026-01-01',
              ),
            );
        final personA = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Ali A',
                rutbe: 'J.Uzm.Çvş.',
                birlik: '1. Bl.',
                timId: Value(teamA),
                kayitTarihi: '2026-01-01',
              ),
            );
        final personB = await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: 'Veli B',
                rutbe: 'J.Uzm.Çvş.',
                birlik: '2. Bl.',
                timId: Value(teamB),
                kayitTarihi: '2026-01-01',
              ),
            );

        // Team A operational card
        final actA = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'HEYBET',
                tarih: '2026-04-10',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-04-10',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: actA,
                personelId: personA,
                gorevVeyaIzin: 'HEYBET',
                gorevTimId: Value(teamA),
                durum: 'onaylandi',
              ),
            );

        // Team B operational card (must NOT leak to Team A commander)
        final actB = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'GÜLÜŞKÜR',
                tarih: '2026-04-10',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-04-10',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: actB,
                personelId: personB,
                gorevVeyaIzin: 'GÜLÜŞKÜR',
                gorevTimId: Value(teamB),
                durum: 'onaylandi',
              ),
            );

        // Leave-only card for Team A (must NOT count as operational active card)
        final leaveAct = await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'İZİN LİSTESİ',
                tarih: '2026-04-10',
                olusturanKullanici: 'admin',
                olusturmaTarihi: '2026-04-10',
              ),
            );
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: leaveAct,
                personelId: personA,
                gorevVeyaIzin: 'İZİNLİ',
                gorevTimId: Value(teamA),
                durum: 'onaylandi',
              ),
            );

        final loader = DashboardOverviewLoader(db);
        final overview = await loader.load(
          session: UserSessionState(
            username: 'cmdA',
            role: UserRole.teamCommander,
            timId: teamA,
          ),
          now: DateTime(2026, 4, 10, 10, 0),
          authorizedTeamId: teamA,
          readDeviceStorage: false,
        );

        expect(overview.today.cards.map((c) => c.title).toList(), ['HEYBET']);
        expect(overview.today.activeCardCount, 1);
      },
    );

    test('admin activeCardCount counts visible operational cards only',
        () async {
      final person = await db.into(db.personelTable).insert(
            PersonelTableCompanion.insert(
              adSoyad: 'Test Admin Person',
              rutbe: 'J.Uzm.Çvş.',
              birlik: 'K.H',
              kayitTarihi: '2026-01-01',
            ),
          );
      final leaveAct = await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'İZİN',
              tarih: '2026-04-10',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-04-10',
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: leaveAct,
              personelId: person,
              gorevVeyaIzin: 'İZİNLİ',
              durum: 'onaylandi',
            ),
          );

      final overview = await DashboardOverviewLoader(db).load(
        session: const UserSessionState(
          username: 'admin',
          role: UserRole.admin,
        ),
        now: DateTime(2026, 4, 10, 10, 0),
        readDeviceStorage: false,
      );

      expect(overview.today.cards, isEmpty);
      expect(overview.today.activeCardCount, 0);
    });
  });

  group('DashboardOverviewData.isBackupRecent clock determinism', () {
    test('uses injected asOf clock rather than DateTime.now()', () {
      final fixedNow = DateTime(2026, 4, 10, 12, 0);
      final recent = DashboardOverviewData.placeholder(fixedNow).copyWithBackup(
        lastBackupAt: DateTime(2026, 4, 5, 12, 0),
        asOf: fixedNow,
      );
      final stale = DashboardOverviewData.placeholder(fixedNow).copyWithBackup(
        lastBackupAt: DateTime(2026, 4, 1, 12, 0),
        asOf: fixedNow,
      );

      expect(recent.isBackupRecent, isTrue);
      expect(stale.isBackupRecent, isFalse);
    });
  });
}

extension on DashboardOverviewData {
  DashboardOverviewData copyWithBackup({
    required DateTime lastBackupAt,
    required DateTime asOf,
  }) =>
      DashboardOverviewData(
        isLoaded: isLoaded,
        activePersonnelCount: activePersonnelCount,
        squadCount: squadCount,
        today: today,
        tomorrow: tomorrow,
        squadNames: squadNames,
        lastBackupAt: lastBackupAt,
        asOf: asOf,
      );
}
