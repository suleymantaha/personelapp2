import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/notifications/app_notification_host.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_activity_converter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_preview_screen.dart';
import 'package:personelapp2/features/temgundrap/presentation/view_models/temgundrap_operation_draft.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_commander_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_editor_dialog.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_timeline_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  testWidgets('P0: TemgundrapTimelineCard does not crash on late-evening operations at narrow width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final lateOps = [
      TemgundrapOperation(
        id: 'late-1',
        issuingUnit: defaultTemgundrapIssuingUnit,
        operationArea: 'KOVANCILAR AÜB.',
        commander: const CommanderSnapshot(personnelId: 1, name: 'Test', rank: 'J.Ütğm.', phone: '532 111 22 33'),
        strength: const TemgundrapStrength(officer: 1),
        vehicles: const [],
        startAt: DateTime(2026, 10, 5, 22, 30),
        endAt: DateTime(2026, 10, 6, 6, 0),
        purpose: 'KIŞLA EMNİYETİ',
        description: '',
      ),
      TemgundrapOperation(
        id: 'late-2',
        issuingUnit: defaultTemgundrapIssuingUnit,
        operationArea: 'HEYBET',
        commander: const CommanderSnapshot(personnelId: 2, name: 'Test 2', rank: 'J.Ütğm.', phone: '532 111 22 44'),
        strength: const TemgundrapStrength(officer: 1),
        vehicles: const [],
        startAt: DateTime(2026, 10, 5, 23, 45),
        endAt: DateTime(2026, 10, 6, 5, 0),
        purpose: 'GÖREVLENDİRME',
        description: '',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: TemgundrapTimelineCard(operations: lateOps, conflictMap: const {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('temgundrap-timeline-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TemgundrapCommanderPicker syncs via didUpdateWidget and preserves legacy commander on phone edit', (tester) async {
    CommanderSnapshot? latest;
    const opt1 = TemgundrapCommanderOption(id: 1, name: 'ALİ YILMAZ', rank: 'J.Ütğm.', phone: '5321112233');
    const opt2 = TemgundrapCommanderOption(id: 2, name: 'VELİ KAYA', rank: 'J.Tğm.', phone: '5334445566');

    final notifier = ValueNotifier<CommanderSnapshot?>(
      const CommanderSnapshot(personnelId: null, name: 'ESKİ KOMUTAN', rank: 'J.Bnb.', phone: ''),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<CommanderSnapshot?>(
            valueListenable: notifier,
            builder: (_, val, __) => TemgundrapCommanderPicker(
              options: const [opt1, opt2],
              initialValue: val,
              onChanged: (v) => latest = v,
            ),
          ),
        ),
      ),
    );

    // Edit phone when legacy commander is not in options -> must preserve name/rank
    await tester.enterText(find.byKey(const Key('commander-phone')), '05321112233');
    await tester.pump();
    expect(latest?.name, 'ESKİ KOMUTAN');
    expect(latest?.phone, '532 111 22 33');

    // Update initialValue externally (as when applying a preset)
    notifier.value = const CommanderSnapshot(
      personnelId: 2,
      name: 'VELİ KAYA',
      rank: 'J.Tğm.',
      phone: '533 444 55 66',
    );
    await tester.pumpAndSettle();

    final phoneField = tester.widget<TextFormField>(find.byKey(const Key('commander-phone')));
    expect(phoneField.controller?.text, '533 444 55 66');
    notifier.dispose();
  });

  testWidgets('TemgundrapOperationEditorDialog updates live preview and area dropdown on preset apply', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allPersonnelProvider.overrideWith((ref) => Stream.value(<PersonelTableData>[])),
        ],
        child: const MaterialApp(
          home: AppNotificationHost(child: TemgundrapOperationEditorDialog()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Select a built-in preset -> area dropdown & live preview must both reflect it
    await tester.tap(find.byKey(const Key('operation-preset-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Heybet Tepe').last);
    await tester.pumpAndSettle();

    final livePreview = find.byKey(const Key('operation-live-preview'));
    expect(
      find.descendant(of: livePreview, matching: find.textContaining('KOVANCILAR-HEYBET TEPE BÖLGESİ')),
      findsOneWidget,
    );
    final areaDropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const Key('operation-area-picker')),
    );
    expect(areaDropdown.initialValue, 'KOVANCILAR-HEYBET TEPE BÖLGESİ');

    // Change purpose manually -> live preview must refresh immediately
    await tester.tap(find.byKey(const Key('operation-purpose')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ASAYİŞ').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: livePreview, matching: find.text('ASAYİŞ')),
      findsOneWidget,
    );
  });

  test('TemgundrapOperationDraft validates empty commander name and normalizes vehicle plates', () {
    final draft = TemgundrapOperationDraft()
      ..setOperationArea('KOVANCILAR AÜB.')
      ..setCommander(const CommanderSnapshot(personnelId: null, name: '   ', rank: '', phone: '532 111 22 33'));

    expect(draft.validate(), isNotNull);

    expect(draft.addVehicle(const TemgundrapVehicleAssignment(model: 'KİRPİ', plate: '23 AA 123')), isTrue);
    expect(draft.addVehicle(const TemgundrapVehicleAssignment(model: 'KİRPİ', plate: '23aa123')), isFalse);
  });

  test('Turkish case folding in TemgundrapCatalogStore and forceDescription', () async {
    SharedPreferences.setMockInitialValues({});
    final store = TemgundrapCatalogStore();

    // Adding lowercase 'kirpi' should merge into 'KİRPİ', NOT create 'KIRPI'
    final updated = await store.addVehiclePlate('kirpi', '23 jaa 101');
    expect(updated.vehicles.containsKey('KIRPI'), isFalse);
    expect(updated.vehicles['KİRPİ'], contains('23 JAA 101'));

    final op = TemgundrapOperation(
      id: 'op-tr',
      issuingUnit: defaultTemgundrapIssuingUnit,
      operationArea: 'KOVANCILAR AÜB.',
      commander: const CommanderSnapshot(personnelId: 1, name: 'A', rank: 'B', phone: '5321112233'),
      strength: const TemgundrapStrength(officer: 1),
      vehicles: const [TemgundrapVehicleAssignment(model: 'kirpi', plate: '23 JAA 101')],
      startAt: DateTime(2026, 10, 5, 8, 0),
      endAt: DateTime(2026, 10, 5, 17, 0),
      purpose: 'GÖREVLENDİRME',
      description: '',
    );
    expect(op.forceDescription, contains('(1) KİRPİ'));
  });

  test('TemgundrapActivityConverter.convertAll supports timeRangeOverride', () {
    const activity = GunlukFaaliyetTableData(
      id: 7,
      faaliyetAdi: 'KOVANCILAR DEVRİYE',
      tarih: '2026-10-05',
      olusturanKullanici: 'admin',
      olusturmaTarihi: '2026-10-05',
    );
    final ops = TemgundrapActivityConverter.convertAll(
      activities: const [activity],
      allAssignments: const [],
      personnelMap: const {},
      timeRangeOverride: '21:00-05:00',
    );
    expect(ops.single.startAt, DateTime(2026, 10, 5, 21, 0));
    expect(ops.single.endAt, DateTime(2026, 10, 6, 5, 0));
  });

  testWidgets('TemgundrapPreviewScreen disables output buttons while pending', (tester) async {
    final completer = Completer<void>();
    final doc = TemgundrapDocument(
      id: 'doc-1',
      date: DateTime(2026, 10, 5),
      unitTitle: defaultTemgundrapUnitTitle,
      approverName: '',
      approverRank: '',
      approverDuty: '',
      operations: const [],
      isDraft: true,
      updatedAt: DateTime(2026, 10, 5),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TemgundrapPreviewScreen(
          document: doc,
          onPrint: () => completer.future,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('preview-print')));
    await tester.pump();

    final printBtn = tester.widget<FilledButton>(find.byKey(const Key('preview-print')));
    final excelBtn = tester.widget<FilledButton>(find.byKey(const Key('preview-excel')));
    expect(printBtn.onPressed, isNull);
    expect(excelBtn.onPressed, isNull);

    completer.complete();
    await tester.pumpAndSettle();
  });
}
