import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/presentation/widgets/carryover_rules_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/monthly_batch_controls_card.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {double width = 360}) {
  return MaterialApp(
    theme: AppTheme.darkMilitaryTheme,
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

GunlukFaaliyetTableData _card(int id, String date, String name) =>
    GunlukFaaliyetTableData(
      id: id,
      tarih: date,
      faaliyetAdi: name,
      olusturanKullanici: 'test',
      olusturmaTarihi: '2026-12-01T08:00:00Z',
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
  });

  testWidgets(
      'MonthlyBatchControlsCard renders cleanly at 360px and toggles options',
      (tester) async {
    var format = MonthlyBatchExportFormat.excelMultiSheet;
    var applyX = false;
    var rank = true;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: MonthlyBatchControlsCard(
              readyDays: 31,
              totalDays: 31,
              format: format,
              applyXRule: applyX,
              rankOrdered: rank,
              exporting: false,
              onFormatChanged: (f) => setState(() => format = f),
              onApplyXRuleChanged: (v) => setState(() => applyX = v),
              onRankOrderChanged: (v) => setState(() => rank = v),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tek Excel'), findsOneWidget);
    expect(find.text('Ayrı PDF'), findsOneWidget);
    expect(find.text('Ayrı Excel'), findsOneWidget);
    expect(find.text('20 Gün X Sınırı Uygula'), findsOneWidget);
    expect(find.text('Rütbe Sırasına Göre'), findsOneWidget);

    await tester.tap(find.text('Ayrı Excel'));
    await tester.pumpAndSettle();
    expect(format, MonthlyBatchExportFormat.excel);
  });

  testWidgets('MonthlyBatchDayTile renders pills and customized badge',
      (tester) async {
    final plan = MonthlyBatchDayPlan(
      date: '2026-12-05',
      currentCards: [_card(1, '2026-12-05', 'HEYBET')],
      previousCards: [_card(2, '2026-12-04', 'Nöbet')],
      selectedCurrentIds: const [1],
      selectedPreviousIds: const [2],
      cardPeople: const {
        1: {10, 11},
        2: {12},
      },
      isCustomized: true,
    );

    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        MonthlyBatchDayTile(
          plan: plan,
          onTap: () => tapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('05'), findsOneWidget);
    expect(find.text('Bugün: 1'), findsOneWidget);
    expect(find.text('Devreden: 1'), findsOneWidget);
    expect(find.text('3 kişi'), findsOneWidget);
    expect(find.text('Elle düzenlendi'), findsOneWidget);

    await tester.tap(find.byType(MonthlyBatchDayTile));
    expect(tapped, isTrue);
  });

  testWidgets('CarryoverRulesDialog adds rule and saves as bottom sheet',
      (tester) async {
    Set<String>? saved;
    await tester.pumpWidget(
      _wrap(
        CarryoverRulesDialog(
          initialRules: const {'NÖBET', 'HAZIR KITA'},
          onSave: (rules) async => saved = rules,
        ),
        width: 400,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Devreden Görev Kuralları'), findsOneWidget);
    expect(find.text('AKTİF KURALLAR (2)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'KULE');
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();

    expect(find.text('AKTİF KURALLAR (3)'), findsOneWidget);
    expect(find.text('KULE'), findsOneWidget);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(saved, containsAll(['NÖBET', 'HAZIR KITA', 'KULE']));
  });
}
