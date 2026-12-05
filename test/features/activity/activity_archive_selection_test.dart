import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/activity_archive_screen.dart';

void main() {
  testWidgets('long press enables multi-select and opens export options', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    const months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    final now = DateTime.now();
    final headerDateStr = '${now.day} ${months[now.month - 1]} ${now.year}';

    final activities = [
      GunlukFaaliyetTableData(
        id: 1,
        faaliyetAdi: 'Birinci Faaliyet',
        tarih: todayStr,
        olusturanKullanici: 'admin',
        olusturmaTarihi: '',
      ),
      GunlukFaaliyetTableData(
        id: 2,
        faaliyetAdi: 'İkinci Faaliyet',
        tarih: todayStr,
        olusturanKullanici: 'admin',
        olusturmaTarihi: '',
      ),
    ];

    await database.into(database.kullaniciTable).insert(
          KullaniciTableCompanion.insert(
              kullaniciAdi: 'admin', rol: 'yönetici'),
        );
    final personnelId = await database.into(database.personelTable).insert(
          PersonelTableCompanion.insert(
            adSoyad: 'Synthetic archive person',
            rutbe: 'Er',
            birlik: 'Test',
            kayitTarihi: todayStr,
          ),
        );
    for (final activity in activities) {
      await database.into(database.gunlukFaaliyetTable).insert(activity);
      await database.into(database.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: activity.id,
              personelId: personnelId,
              gorevVeyaIzin: 'GÖREVLİ',
              durum: 'onaylandi',
            ),
          );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          userSessionProvider.overrideWith(
            (ref) => const UserSessionState(
              username: 'admin',
              role: UserRole.admin,
            ),
          ),
          filteredActivitiesProvider.overrideWith(
            (ref) => Stream.value(activities),
          ),
          historicalPersonnelProvider
              .overrideWith((ref) => Stream.value(const [])),
          allSquadsProvider.overrideWith(
            (ref) => Stream.value(const [
              TimTableData(id: 1, timAdi: 'K.H', olusturmaTarihi: ''),
            ]),
          ),
          pendingAssignmentsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const MaterialApp(home: ActivityArchiveScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(headerDateStr), findsOneWidget);
    expect(find.text('2 faaliyet'), findsOneWidget);
    expect(
        find.byKey(const Key('archive-calendar-date-button')), findsOneWidget);
    expect(find.text('KONTROL MERKEZİ'), findsNothing);
    expect(find.text('Tüm Timler'), findsNothing);
    expect(find.text('K.H'), findsNothing);
    expect(find.text('Günün çıktısını al'), findsNothing);

    await tester.tap(find.byTooltip('Arşiv işlemleri'));
    await tester.pumpAndSettle();
    expect(find.text('Günün çıktısını al'), findsOneWidget);

    await tester.tap(find.text('Günün çıktısını al'));
    await tester.pumpAndSettle();
    expect(find.text('PDF Belgesi Paylaş'), findsNothing);
    final continueButton = find.byKey(const Key('archive-export-selected'));
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.tap(find.byKey(const Key('activity-card-1')));
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('PDF Belgesi Paylaş'), findsOneWidget);
    expect(find.text('Doğrudan Yazdır'), findsOneWidget);

    Navigator.of(tester.element(find.text('PDF Belgesi Paylaş'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity-selection-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Arşiv işlemleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('archive-export-day')));
    await tester.pumpAndSettle();
    expect(find.text('PDF Belgesi Paylaş'), findsNothing);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.tap(find.byKey(const Key('activity-selection-close')));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const Key('activity-card-1')));
    await tester.pump();
    expect(find.text('1 faaliyet seçildi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('activity-card-2')));
    await tester.pump();
    expect(find.text('2 faaliyet seçildi'), findsOneWidget);

    expect(
        find.byKey(const Key('activity-selection-temgundrap')), findsOneWidget);

    await tester.tap(find.byKey(const Key('activity-selection-export')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('export-option-temgundrap')), findsOneWidget);
    expect(find.text('PDF Belgesi Paylaş'), findsOneWidget);
    expect(find.text('Doğrudan Yazdır'), findsOneWidget);
    expect(find.text('Excel Olarak Aktar (.xlsx)'), findsOneWidget);
    expect(find.text('Metin Listesi Paylaş'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
