import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_archive_picker_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_hub_widgets.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_live_preview_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_timeline_card.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_time_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

TemgundrapOperation _op({
  required String id,
  String area = 'KOVANCILAR AÜB.',
  String commanderName = 'ÇAĞLAR ÇUBUK',
  List<TemgundrapVehicleAssignment> vehicles = const [],
  required DateTime startAt,
  required DateTime endAt,
}) =>
    TemgundrapOperation(
      id: id,
      issuingUnit: 'ELAZIĞ İL J.K.LIĞI',
      operationArea: area,
      commander: CommanderSnapshot(
        personnelId: 1,
        name: commanderName,
        rank: 'J.ASB.ÜÇVŞ.',
        phone: '0535 000 00 01',
      ),
      strength: const TemgundrapStrength(nco: 1, specialistSergeant: 5),
      vehicles: vehicles,
      startAt: startAt,
      endAt: endAt,
      purpose: 'GÖREVLENDİRME',
      description: 'Test açıklaması',
    );

void main() {
  group('TemgundrapConflictChecker', () {
    test('detects overlapping commander and vehicle plate conflicts', () {
      final op1 = _op(
        id: '1',
        commanderName: 'ÇAĞLAR ÇUBUK',
        vehicles: const [
          TemgundrapVehicleAssignment(model: 'KİRPİ', plate: '23 JAA 293'),
        ],
        startAt: DateTime(2026, 12, 21, 7, 0),
        endAt: DateTime(2026, 12, 21, 10, 0),
      );
      final candidate = _op(
        id: '2',
        commanderName: 'çağlar çubuk',
        vehicles: const [
          TemgundrapVehicleAssignment(model: 'KİRPİ', plate: '23jaa293'),
        ],
        startAt: DateTime(2026, 12, 21, 9, 0),
        endAt: DateTime(2026, 12, 21, 12, 0),
      );

      final conflicts = TemgundrapConflictChecker.check(
        candidate: candidate,
        existing: [op1],
      );
      expect(conflicts.length, 2);
      expect(
        conflicts.map((c) => c.kind).toSet(),
        {TemgundrapConflictKind.commander, TemgundrapConflictKind.vehicle},
      );
    });

    test('adjacent time windows and excluded self do not conflict', () {
      final op1 = _op(
        id: '1',
        startAt: DateTime(2026, 12, 21, 7, 0),
        endAt: DateTime(2026, 12, 21, 10, 0),
      );
      final adjacent = _op(
        id: '2',
        startAt: DateTime(2026, 12, 21, 10, 0),
        endAt: DateTime(2026, 12, 21, 13, 0),
      );

      expect(
        TemgundrapConflictChecker.check(
          candidate: adjacent,
          existing: [op1],
        ),
        isEmpty,
      );
      expect(
        TemgundrapConflictChecker.check(
          candidate: op1,
          existing: [op1],
          excludeIndex: 0,
        ),
        isEmpty,
      );
      expect(TemgundrapConflictChecker.checkAll([op1, adjacent]), isEmpty);
    });
  });

  group('TemgundrapScheduleShifter', () {
    test('shifts window while preserving time and +1 day span', () {
      final shifted = TemgundrapScheduleShifter.shiftWindow(
        origStart: DateTime(2026, 12, 20, 20, 0),
        origEnd: DateTime(2026, 12, 21, 8, 30),
        targetDate: DateTime(2026, 12, 25),
      );
      expect(shifted.startAt, DateTime(2026, 12, 25, 20, 0));
      expect(shifted.endAt, DateTime(2026, 12, 26, 8, 30));
    });

    test('duplicates operation with a new unique id', () {
      final src = _op(
        id: 'src',
        startAt: DateTime(2026, 12, 21, 8, 0),
        endAt: DateTime(2026, 12, 21, 17, 0),
      );
      final dup = TemgundrapScheduleShifter.duplicate(src);
      expect(dup.id, isNot(equals(src.id)));
      expect(dup.operationArea, src.operationArea);
      expect(dup.startAt, src.startAt);
      expect(dup.endAt, src.endAt);
    });

    test('parses compact military times and rejects invalid values', () {
      expect(
        TemgundrapScheduleShifter.parseCompactTime('0700'),
        (hour: 7, minute: 0),
      );
      expect(
        TemgundrapScheduleShifter.parseCompactTime('730'),
        (hour: 7, minute: 30),
      );
      expect(
        TemgundrapScheduleShifter.parseCompactTime('09:45'),
        (hour: 9, minute: 45),
      );
      expect(
        TemgundrapScheduleShifter.parseCompactTime('14.15'),
        (hour: 14, minute: 15),
      );
      expect(TemgundrapScheduleShifter.parseCompactTime('2560'), isNull);
      expect(TemgundrapScheduleShifter.parseCompactTime('abc'), isNull);
    });
  });

  group('TemgundrapMissionPreset & CatalogStore', () {
    test('built-in presets resolve overnight window properly', () {
      expect(builtInTemgundrapPresets.length, 5);
      final kisla = builtInTemgundrapPresets[2];
      final window = kisla.resolveWindow(DateTime(2026, 12, 24));
      expect(window.startAt, DateTime(2026, 12, 24, 9, 0));
      expect(window.endAt, DateTime(2026, 12, 25, 9, 0));
    });

    test('catalog store persists vehicles and custom presets', () async {
      SharedPreferences.setMockInitialValues({});
      final store = TemgundrapCatalogStore();

      await store.addVehiclePlate('KİRPİ', '23 JAA 293');
      var data = await store.load();
      expect(data.vehicles['KİRPİ'], contains('23 JAA 293'));

      final preset = TemgundrapMissionPreset.fromOperation(
        id: 'p1',
        name: 'Kuzey Devriye',
        operation: _op(
          id: 'o1',
          startAt: DateTime(2026, 12, 21, 8, 0),
          endAt: DateTime(2026, 12, 22, 8, 0),
        ),
      );
      await store.savePreset(preset);
      data = await store.load();
      expect(data.customPresets.length, 1);
      expect(data.customPresets.first.daySpan, 1);

      await store.deletePreset('p1');
      data = await store.load();
      expect(data.customPresets, isEmpty);

      await store.removeVehiclePlate('KİRPİ', '23 JAA 293');
      data = await store.load();
      expect(data.vehicles['KİRPİ'], isEmpty);
    });
  });

  group('Temgundrap workflow widgets', () {
    testWidgets('operation card triggers reorder, duplicate and shows conflict',
        (tester) async {
      var moved = 0;
      var duplicated = false;
      final op1 = _op(
        id: '1',
        startAt: DateTime(2026, 12, 21, 8, 0),
        endAt: DateTime(2026, 12, 21, 12, 0),
      );
      final op2 = _op(
        id: '2',
        startAt: DateTime(2026, 12, 21, 9, 0),
        endAt: DateTime(2026, 12, 21, 11, 0),
      );
      final conflicts = TemgundrapConflictChecker.check(
        candidate: op1,
        existing: [op1, op2],
        excludeIndex: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TemgundrapOperationCard(
              index: 0,
              totalCount: 2,
              operation: op1,
              conflicts: conflicts,
              onEdit: () {},
              onDelete: () {},
              onDuplicate: () => duplicated = true,
              onMoveUp: () => moved = -1,
              onMoveDown: () => moved = 1,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await tester.tap(find.byKey(const Key('duplicate-operation-0')));
      expect(duplicated, isTrue);
      await tester.tap(find.byKey(const Key('move-down-operation-0')));
      expect(moved, 1);
    });

    testWidgets('time section supports +1 day button', (tester) async {
      var plusOneTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TemgundrapTimeSection(
              startAt: DateTime(2026, 12, 21, 9, 0),
              endAt: DateTime(2026, 12, 21, 17, 0),
              onStartTap: () {},
              onEndTap: () {},
              onEndPlusOneDay: () => plusOneTapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('operation-end-plus-one-day')));
      expect(plusOneTapped, isTrue);
    });

    testWidgets('archive picker returns selected shifted operations',
        (tester) async {
      TemgundrapArchivePickResult? result;
      final doc = TemgundrapDocument(
        id: 'd1',
        date: DateTime(2026, 12, 18),
        unitTitle: 'TEST',
        approverName: '',
        approverRank: '',
        approverDuty: '',
        operations: [
          _op(
            id: 'a1',
            area: 'BÖLGE A',
            startAt: DateTime(2026, 12, 18, 7, 0),
            endAt: DateTime(2026, 12, 18, 10, 0),
          ),
          _op(
            id: 'a2',
            area: 'BÖLGE B',
            startAt: DateTime(2026, 12, 18, 11, 0),
            endAt: DateTime(2026, 12, 18, 14, 0),
          ),
        ],
        isDraft: false,
        updatedAt: DateTime(2026, 12, 18),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<TemgundrapArchivePickResult>(
                    context: context,
                    builder: (_) => TemgundrapArchivePickerDialog(
                      documents: [doc],
                      targetDate: DateTime(2026, 12, 25),
                    ),
                  );
                },
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('archive-op-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('archive-add-selected')));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.replaceExisting, isFalse);
      expect(result!.operations.length, 1);
      expect(result!.operations.first.operationArea, 'BÖLGE B');
      expect(result!.operations.first.startAt, DateTime(2026, 12, 25, 11, 0));
    });

    test('includes built-in operational areas, purposes, and description templates', () {
      expect(defaultTemgundrapOperationAreas, contains('KOVANCILAR AÜB.'));
      expect(
        defaultTemgundrapOperationAreas,
        contains('KOVANCILAR-HEYBET TEPE BÖLGESİ'),
      );
      expect(
        defaultTemgundrapOperationAreas,
        contains('GÜLÜŞKÜR J.KRK.K.LIĞI TUNCELİ/ELMALIK J.KRK.K.LIĞI ARASI'),
      );
      expect(
        defaultTemgundrapOperationAreas.last,
        customTemgundrapOperationArea,
      );
      expect(defaultTemgundrapPurposes, contains('KIŞLA EMNİYETİ'));
      expect(
        defaultTemgundrapPurposes,
        contains('TERÖRLE MÜCADELE HAREKATI KAPSAMINDA\nKEŞİF/GÖZETLEME'),
      );
      expect(defaultTemgundrapDescriptionTemplates, hasLength(5));
      expect(
        defaultTemgundrapDescriptionTemplates.any(
          (t) => t.text.contains('BÖLBÖLGESİNİN'),
        ),
        isFalse,
      );
    });

    test('catalog migration merges new defaults without dropping custom entries', () {
      final migrated = TemgundrapCatalogData.fromJson({
        'operationAreas': ['ÖZEL BÖLGE'],
        'purposes': ['ÖZEL MAKSAT'],
      });
      expect(migrated.operationAreas, contains('ÖZEL BÖLGE'));
      expect(migrated.operationAreas, contains('KOVANCILAR AÜB.'));
      expect(migrated.purposes, contains('ÖZEL MAKSAT'));
      expect(migrated.purposes, contains('KIŞLA EMNİYETİ'));
    });

    testWidgets('timeline card, summary bento and live preview render cleanly', (tester) async {
      final op1 = TemgundrapOperation(
        id: 't1',
        issuingUnit: defaultTemgundrapIssuingUnit,
        operationArea: 'KOVANCILAR AÜB.',
        commander: const CommanderSnapshot(
          personnelId: 1,
          name: 'TEST KOMUTAN',
          rank: 'J.Asb.Üçvş.',
          phone: '532 000 00 00',
        ),
        strength: const TemgundrapStrength(officer: 1, nco: 2, specialistSergeant: 8),
        vehicles: const [TemgundrapVehicleAssignment(model: 'KİRPİ', plate: '23 J 0042')],
        startAt: DateTime(2026, 12, 20, 7, 0),
        endAt: DateTime(2026, 12, 20, 12, 0),
        purpose: 'KIŞLA EMNİYETİ',
        description: 'TEST',
      );
      final doc = TemgundrapDocument(
        id: 'd1',
        unitTitle: 'TEST BİRLİK',
        date: DateTime(2026, 12, 20),
        approverName: '',
        approverRank: '',
        approverDuty: '',
        operations: [op1],
        isDraft: true,
        updatedAt: DateTime(2026, 12, 20),
      );
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: ListView(
              children: [
                TemgundrapSummaryBento(documents: [doc]),
                TemgundrapTimelineCard(
                  operations: [op1],
                  conflictMap: const {},
                  onTapOperation: (i) => tapped = i,
                ),
                TemgundrapLivePreviewCard(
                  operationArea: op1.operationArea,
                  purpose: op1.purpose,
                  startAt: op1.startAt,
                  endAt: op1.endAt,
                  strength: op1.strength,
                  vehicles: op1.vehicles,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('temgundrap-timeline-card')), findsOneWidget);
      expect(find.byKey(const Key('operation-live-preview')), findsOneWidget);
      expect(find.textContaining('(11) PERSONEL'), findsOneWidget);
      expect(find.textContaining('KİRPİ (23 J 0042)'), findsOneWidget);
      await tester.tap(find.textContaining('KOVANCILAR AÜB.').first);
      expect(tapped, 0);
    });
  });
}
