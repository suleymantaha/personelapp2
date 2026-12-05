import 'dart:async';
import 'dart:io';
import 'package:personelapp2/core/navigation/app_navigator.dart';

import 'package:excel/excel.dart' hide Border;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart' hide BorderStyle;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_detail_sheet.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'only separate Excel action adds previous day; normal text stays unchanged',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.into(db.kullaniciTable).insert(
            KullaniciTableCompanion.insert(
                kullaniciAdi: 'admin', rol: 'yönetici'),
          );
      for (final name in ['Bugünün personeli', 'Önceki gün personeli']) {
        await db.into(db.personelTable).insert(
              PersonelTableCompanion.insert(
                adSoyad: name,
                rutbe: 'J.Uzm.Çvş.',
                birlik: 'Eski birlik',
                kayitTarihi: '',
              ),
            );
      }
      for (final date in ['2026-08-01', '2026-08-02']) {
        await db.into(db.gunlukFaaliyetTable).insert(
              GunlukFaaliyetTableCompanion.insert(
                faaliyetAdi: 'Heybet',
                tarih: date,
                olusturanKullanici: 'admin',
                olusturmaTarihi: date,
              ),
            );
      }
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: 1,
              personelId: 2,
              gorevVeyaIzin: 'HAZIR KITA',
              durum: 'onaylandi',
              aciklama: const Value('Eklenmemeli'),
            ),
          );
      await db.into(db.faaliyetPersonelAtamaTable).insert(
            FaaliyetPersonelAtamaTableCompanion.insert(
              faaliyetId: 2,
              personelId: 1,
              gorevVeyaIzin: 'HAZIR KITA',
              durum: 'onaylandi',
              aciklama: const Value('Eklenmemeli'),
            ),
          );
      await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'Devriye',
              tarih: '2026-08-01',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-08-01',
            ),
          );
      await db.into(db.gunlukFaaliyetTable).insert(
            GunlukFaaliyetTableCompanion.insert(
              faaliyetAdi: 'Bugünkü Devriye',
              tarih: '2026-08-02',
              olusturanKullanici: 'admin',
              olusturmaTarihi: '2026-08-02',
            ),
          );
      for (final id in [1, 2]) {
        await db.into(db.faaliyetPersonelAtamaTable).insert(
              FaaliyetPersonelAtamaTableCompanion.insert(
                faaliyetId: 4,
                personelId: id,
                gorevVeyaIzin: 'HAZIR KITA',
                durum: 'onaylandi',
              ),
            );
      }
      final activity = (await db.select(db.gunlukFaaliyetTable).get())
          .singleWhere((a) => a.id == 2);
      final assignments = await db.select(db.faaliyetPersonelAtamaTable).get();
      final personnel = await db.select(db.personelTable).get();
      final dir = Directory.systemTemp.createTempSync('separate_heybet_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final shares = <Map<dynamic, dynamic>>[];
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(paths, (_) async => dir.path);
      addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
      const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');

      messenger.setMockMethodCallHandler(shareChannel, (call) async {
        shares.add(call.arguments as Map<dynamic, dynamic>);
        return 'dev.test.viewer';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(shareChannel, null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            userSessionProvider.overrideWith(
              (ref) => const UserSessionState(
                username: 'admin',
                role: UserRole.admin,
              ),
            ),
            allPersonnelProvider.overrideWith((ref) => Stream.value(personnel)),
            allSquadsProvider.overrideWith(
              (ref) => Stream.value(<TimTableData>[]),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActivityAssignmentDetails(
                activity: activity,
                assignments: assignments
                    .where((a) => a.faaliyetId == activity.id)
                    .toList(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Önceki gün personeli'), findsNothing);
      expect(find.text('Kartları birleştir'), findsNothing);
      Future<void> choose(
        String label, {
        Future<void> Function()? afterPreview,
      }) async {
        while (AppNotifications.controller.current != null) {
          AppNotifications.controller.dismiss();
        }
        if (label != 'Kartları birleştir') {
          await tester.tap(find.byKey(const Key('activity-detail-export')));
          await tester.pumpAndSettle();
        }
        debugPrint(
          'Heybet flow start: $label, mutation=${afterPreview != null}',
        );
        final expectedShares = shares.length + 1;
        if (label == 'Kartları birleştir') {
          // Exercise the combined-output route independently of detail actions.
          // The archive entry point is covered by archive_router_flow_test.
          unawaited(AppNavigator.toRosterOutput(
            tester.element(find.byType(ActivityAssignmentDetails)),
            initialDate: activity.tarih,
          ));
        } else {
          await tester.tap(find.text(label));
        }
        await tester.pumpAndSettle();
        if (label == 'Kartları birleştir') {
          Future<void> selectCard(String key) async {
            final target = find.byKey(ValueKey(key));
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            final previewTop =
                tester.getTopLeft(find.byKey(const Key('roster-preview'))).dy;
            final cardY = tester.getCenter(target).dy;
            if (cardY >= previewTop) {
              await tester.drag(find.byType(ListView).last,
                  Offset(0, -(cardY - previewTop + 70)));
              await tester.pumpAndSettle();
            }
            await tester.tap(target);
            await tester.pumpAndSettle();
          }

          for (var wait = 0;
              wait < 100 &&
                  find
                      .byKey(const ValueKey('current-activity-4'))
                      .evaluate()
                      .isEmpty;
              wait++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump();
          }
          expect(find.text('Bugünkü Devriye', skipOffstage: false),
              findsOneWidget);
          expect(shares.length, expectedShares - 1);
          expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('roster-preview')))
                .onPressed,
            isNull,
          );
          await selectCard('current-activity-2');
          await tester.tap(find.byKey(const Key('roster-previous-tab')));
          await tester.pumpAndSettle();
          await selectCard('previous-activity-1');
          await tester.tap(find.byKey(const Key('roster-today-tab')));
          await tester.pumpAndSettle();
          await selectCard('current-activity-4');
          await tester.tap(find.byKey(const Key('roster-preview')));
          for (var wait = 0;
              wait < 100 && find.text('Çıktı Hazırlığı').evaluate().isEmpty;
              wait++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump();
          }
          expect(find.text('Çıktı Hazırlığı'), findsOneWidget);
          final showAll = find.byKey(const Key('roster-preview-people-toggle'));
          if (showAll.evaluate().isNotEmpty) {
            await tester.ensureVisible(showAll);
            await tester.drag(
                find.byType(ListView).last, const Offset(0, -220));
            await tester.pumpAndSettle();
            await tester.tap(showAll);
            await tester.pumpAndSettle();
          }
          await tester.scrollUntilVisible(
            find.byKey(const Key('roster-person-2')),
            180,
            scrollable: find.byType(Scrollable).last,
          );
          expect(find.byKey(const Key('roster-person-2')), findsOneWidget);
          expect(shares.length, expectedShares - 1);
          if (afterPreview != null) {
            debugPrint('Heybet preview mutation start');
            await afterPreview();
            debugPrint('Heybet preview mutation complete');
          }
          await tester.tap(find.byKey(const Key('roster-export-rank')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Excel Olarak Aktar (.xlsx)'));
          await tester.pumpAndSettle();
        }
        for (var wait = 0;
            wait < 100 && shares.length < expectedShares;
            wait++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(
          shares.length,
          afterPreview == null ? expectedShares : expectedShares - 1,
        );
        if (afterPreview != null) {
          expect(
            AppNotifications.controller.current?.message,
            contains('Önizlemeyi yeniden açın'),
          );
        }
        if (label == 'Kartları birleştir') {
          while (find.byType(AppBar).evaluate().isNotEmpty) {
            await tester.pageBack();
            await tester.pumpAndSettle();
          }
        }
        debugPrint('Heybet flow complete: $label, shares=${shares.length}');
        await tester.pumpAndSettle();
      }

      await choose('Metin Listesi Paylaş');
      expect(shares.single['text'], contains('Bugünün personeli'));
      expect(shares.single['text'], isNot(contains('Önceki gün personeli')));
      expect(shares.single['text'], contains('Eski birlik'));
      expect(shares.single['text'], contains('HAZIR KITA'));
      List<String> excelValues(Map<dynamic, dynamic> share) {
        final path = (share['paths'] as List).single as String;
        return Excel.decodeBytes(File(path).readAsBytesSync())['İsim Listesi']
            .rows
            .expand((r) => r)
            .map((cell) => cell?.value?.toString() ?? '')
            .toList();
      }

      await choose('Excel Olarak Aktar (.xlsx)');
      final normalExcel = excelValues(shares.last);
      expect(normalExcel, isNot(contains('Önceki gün personeli')));
      expect(normalExcel, contains('Eski birlik'));
      expect(normalExcel, contains('HAZIR KITA'));
      final combinedPaths = <String>[];
      for (var repeat = 0; repeat < 2; repeat++) {
        await choose('Kartları birleştir');
        final path = (shares.last['paths'] as List).single as String;
        combinedPaths.add(path);
        final workbook = Excel.decodeBytes(File(path).readAsBytesSync());
        final sheet = workbook['İsim Listesi'];
        // The seven-column grid preserves five visible fields with horizontal
        // merges; disabling grouping must still prevent vertical data merges.
        expect(
            sheet.spannedItems,
            containsAll([
              'A1:G1',
              'C3:D3',
              'E3:F3',
              'C4:D4',
              'E4:F4',
              'A6:B6',
              'A7:B7',
              'A8:B8',
              'A9:B9',
              'A10:B10',
            ]));
        for (final range in sheet.spannedItems) {
          final ends = range.split(':').map(CellIndex.indexByString).toList();
          if (ends.first.rowIndex >= 2 && ends.first.rowIndex < 4) {
            expect(ends.first.rowIndex, ends.last.rowIndex);
          }
        }
        for (var index = 2; index < 4; index++) {
          for (final column in [0, 1, 2, 4, 6]) {
            final style = sheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: column,
                    rowIndex: index,
                  ),
                )
                .cellStyle;
            expect(
              style?.leftBorder.borderStyle,
              BorderStyle.Thin,
              reason: 'row=$index column=$column',
            );
            expect(style?.rightBorder.borderStyle, BorderStyle.Thin);
            expect(style?.topBorder.borderStyle, BorderStyle.Thin);
            expect(style?.bottomBorder.borderStyle, BorderStyle.Thin);
          }
          expect(
            sheet
                .cell(
                  CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: index),
                )
                .value
                ?.toString(),
            'J.Komd.Öz.Hrk.Tb.Klığı',
          );
          expect(
            sheet
                    .cell(
                      CellIndex.indexByColumnRow(
                        columnIndex: 6,
                        rowIndex: index,
                      ),
                    )
                    .value
                    ?.toString() ??
                '',
            '',
          );
        }
        final values = workbook['İsim Listesi']
            .rows
            .expand((r) => r)
            .map((cell) => cell?.value?.toString() ?? '')
            .toList();
        expect(
          values.indexOf('Bugünün personeli'),
          lessThan(values.indexOf('Önceki gün personeli')),
        );
        expect(values.where((v) => v == 'Bugünün personeli'), hasLength(1));
        expect(values.where((v) => v == 'Önceki gün personeli'), hasLength(1));
        expect(values, contains('İhsan DAĞLI'));
        expect(values, contains('Serdar YILDIZ'));
        expect(values, contains('J.Komd.Öz.Hrk.Tb.Klığı'));
        expect(values, isNot(contains('Eski birlik')));
        expect(values, isNot(contains('Eklenmemeli')));
        expect(values, isNot(contains('HAZIR KITA')));
        expect(shares.last['text'], contains('Seçilen Kartlar'));
      }
      expect(combinedPaths.first, isNot(combinedPaths.last));
      await choose('Excel Olarak Aktar (.xlsx)');
      expect(excelValues(shares.last), normalExcel);
      await choose('Metin Listesi Paylaş');
      expect(shares.last['text'], shares.first['text']);
      expect(await db.select(db.faaliyetPersonelAtamaTable).get(), assignments);
      await choose(
        'Kartları birleştir',
        afterPreview: () async {
          final id = await db.into(db.personelTable).insert(
                PersonelTableCompanion.insert(
                  adSoyad: 'Yeni ana kart personeli',
                  rutbe: 'J.Uzm.Çvş.',
                  birlik: '',
                  kayitTarihi: '',
                ),
              );
          await db.into(db.faaliyetPersonelAtamaTable).insert(
                FaaliyetPersonelAtamaTableCompanion.insert(
                  faaliyetId: 2,
                  personelId: id,
                  gorevVeyaIzin: 'HAZIR KITA',
                  durum: 'onaylandi',
                ),
              );
        },
      );
      await choose(
        'Kartları birleştir',
        afterPreview: () async {
          // This card only supplies duplicate people: row fingerprints alone
          // cannot detect its disappearance after the preview.
          await (db.delete(
            db.faaliyetPersonelAtamaTable,
          )..where((a) => a.faaliyetId.equals(4)))
              .go();
          await (db.delete(
            db.gunlukFaaliyetTable,
          )..where((a) => a.id.equals(4)))
              .go();
        },
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );
}
