import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_screen.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_management_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar.dart';
import 'package:personelapp2/features/matrix/services/excel_xml_generator.dart';

class _FakeActivityRepo extends Fake implements ActivityRepository {
  final List<String> assignedDates = [];

  Future<({int activityId, int assignmentId, int? emptiedSourceActivityId})>
      assignOrMoveOnMatrixDate({
    required int personelId,
    required String targetDate,
    required String duty,
    required UserSessionState actor,
    int? existingActivityId,
    String? newActivityName,
    String? note,
    bool preferExistingSingleCard = false,
    int? moveFromAssignmentId,
  }) async {
    assignedDates.add(targetDate);
    return (activityId: 1, assignmentId: 1, emptiedSourceActivityId: null);
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  const adminSession = UserSessionState(
    username: 'admin',
    role: UserRole.admin,
  );

  const samplePerson = PersonelTableData(
    id: 1,
    adSoyad: 'Test Personel',
    rutbe: 'J.Uzm.Çvş.',
    birlik: '1-B',
    timId: 1,
    kayitTarihi: '2026-01-01',
    aktif: true,
    isDemo: false,
  );

  testWidgets(
    'MatrixInteractiveCalendar clears selected days when selectedMonth changes so Jan 31 never overflows into March',
    (tester) async {
      final fakeRepo = _FakeActivityRepo();
      var month = DateTime(2026, 1);
      late StateSetter outerSetState;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activityRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                outerSetState = setState;
                final daysInMonth =
                    DateTime(month.year, month.month + 1, 0).day;
                return Scaffold(
                  body: SingleChildScrollView(
                    child: MatrixInteractiveCalendar(
                      person: samplePerson,
                      selectedMonth: month,
                      daysInMonth: daysInMonth,
                      statusByDay: const {},
                      session: adminSession,
                      onTapDay: (_, __) {},
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open batch mode in January and select day 31
      await tester.tap(find.text('Seri Ekle/Çıkar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('31'));
      await tester.pumpAndSettle();
      expect(find.text('Ekle (1)'), findsOneWidget);

      // Switch month to February (28 days)
      outerSetState(() => month = DateTime(2026, 2));
      await tester.pumpAndSettle();

      // Stale day 31 must have been cleared
      expect(find.text('Ekle (0)'), findsOneWidget);
    },
  );

  testWidgets(
    'Desktop dark mode table header text has readable contrast (>= 4.5:1) against headerBg',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider.overrideWith(
              (ref) => Stream.value([samplePerson]),
            ),
            allSquadsProvider.overrideWith(
              (ref) => Stream.value([
                const TimTableData(
                  id: 1,
                  timAdi: '1-B Timi',
                  olusturmaTarihi: '',
                ),
              ]),
            ),
            userSessionProvider.overrideWith((ref) => adminSession),
            monthlyMatrixProvider.overrideWith(
              (ref, _) => Stream.value(const {}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkMilitaryTheme,
            home: const MonthlyMatrixScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('1-B Timi'));
      await tester.pumpAndSettle();

      final rankHeader = tester.widget<Text>(find.text('Rütbe'));
      final textColor = rankHeader.style!.color!;
      final headerBg = AppTheme.darkMilitaryTheme
          .extension<
              dynamic>() // checked via luminance difference against #202331
          ;
      expect(headerBg, isNull); // sanity: compute directly against #202331
      const darkHeaderBg = Color(0xFF202331);
      final l1 = textColor.computeLuminance();
      final l2 = darkHeaderBg.computeLuminance();
      final contrast =
          ((l1 > l2 ? l1 : l2) + 0.05) / ((l1 > l2 ? l2 : l1) + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    },
  );

  testWidgets(
    '640px tablet/foldable viewport uses consistent desktop AppBar and desktop body without hybrid SliverAppBar',
    (tester) async {
      tester.view.physicalSize = const Size(640, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider.overrideWith(
              (ref) => Stream.value([samplePerson]),
            ),
            allSquadsProvider.overrideWith(
              (ref) => Stream.value([
                const TimTableData(
                  id: 1,
                  timAdi: '1-B Timi',
                  olusturmaTarihi: '',
                ),
              ]),
            ),
            userSessionProvider.overrideWith((ref) => adminSession),
            monthlyMatrixProvider.overrideWith(
              (ref, _) => Stream.value(const {}),
            ),
          ],
          child: const MaterialApp(home: MonthlyMatrixScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SliverAppBar), findsNothing);
      expect(find.byKey(const ValueKey('matrix-export-button')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'dutyCount badge excludes pending (B) entries and matches approved X count',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final matrix = <int, Map<int, MatrixDayCell>>{
        1: {
          1: MatrixDayCell.fromEntries([
            const MatrixDayEntry(
              activityId: 1,
              activityName: 'HEYBET',
              duty: 'HEYBET',
              assignmentStatus: AssignmentStatus.onaylandi,
              sourceDate: '2026-10-01',
              isContinuationDay: false,
            ),
          ]),
          2: MatrixDayCell.fromEntries([
            const MatrixDayEntry(
              activityId: 2,
              activityName: 'İZİN',
              duty: 'İZİNLİ',
              assignmentStatus: AssignmentStatus.beklemede,
              sourceDate: '2026-10-02',
              isContinuationDay: false,
            ),
          ]),
        },
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historicalPersonnelProvider.overrideWith(
              (ref) => Stream.value([samplePerson]),
            ),
            allSquadsProvider.overrideWith(
              (ref) => Stream.value([
                const TimTableData(
                  id: 1,
                  timAdi: '1-B Timi',
                  olusturmaTarihi: '',
                ),
              ]),
            ),
            userSessionProvider.overrideWith((ref) => adminSession),
            monthlyMatrixProvider.overrideWith(
              (ref, _) => Stream.value(matrix),
            ),
          ],
          child: const MaterialApp(home: MonthlyMatrixScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('1-B Timi'));
      await tester.pumpAndSettle();

      // Should NOT count pending leave 'B' as a 2nd duty!
      // Day 2 header has '2', rowNumber has '1', dutyCount should be '1' (not '2' twice).
      expect(find.text('2'), findsOneWidget); // only Day 2 column header!
    },
  );

  testWidgets(
    'MatrixDayManagementSheet displays İZ badge for approved leave and preserves custom duty in edit dropdown',
    (tester) async {
      final cell = MatrixDayCell.fromEntries([
        const MatrixDayEntry(
          activityId: 10,
          assignmentId: 99,
          activityName: 'Yıllık İzin',
          duty: 'İZİNLİ',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-05',
          isContinuationDay: false,
        ),
        const MatrixDayEntry(
          activityId: 11,
          assignmentId: 100,
          activityName: 'Özel Görev',
          duty: 'ÖZEL KARARGAH NÖBETİ',
          assignmentStatus: AssignmentStatus.onaylandi,
          sourceDate: '2026-10-05',
          isContinuationDay: false,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MatrixDayManagementSheet(
                person: samplePerson,
                date: DateTime(2026, 10, 5),
                cell: cell,
                session: adminSession,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('İZ'), findsOneWidget);

      // Operational duty ('ÖZEL KARARGAH NÖBETİ') sorts first in MatrixDayCell.fromEntries
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();

      expect(find.text('ÖZEL KARARGAH NÖBETİ'), findsOneWidget);
    },
  );

  testWidgets(
    'ExcelXmlGenerator.cleanOldExports deletes stale roster_export_* subdirectories recursively',
    (tester) async {
      await tester.runAsync(() async {
        final root =
            await Directory.systemTemp.createTemp('matrix_clean_test_');
        const channel = MethodChannel('plugins.flutter.io/path_provider');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async => root.path,
        );
        try {
          final oldExportDir = Directory('${root.path}/roster_export_old123')
            ..createSync();
          final oldFile =
              File('${oldExportDir.path}/Faaliyet_Matrisi_2026_10.xlsx')
                ..writeAsBytesSync([1, 2, 3]);
          final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
          oldFile.setLastModifiedSync(twoDaysAgo);

          final freshExportDir =
              Directory('${root.path}/roster_export_fresh456')..createSync();
          File('${freshExportDir.path}/Faaliyet_Matrisi_2026_12.xlsx')
              .writeAsBytesSync([4, 5, 6]);

          await ExcelXmlGenerator.cleanOldExports();

          expect(oldExportDir.existsSync(), isFalse);
          expect(freshExportDir.existsSync(), isTrue);
        } finally {
          tester.binding.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
          if (root.existsSync()) await root.delete(recursive: true);
        }
      });
    },
  );
}
