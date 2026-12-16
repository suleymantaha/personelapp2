import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/dashboard/presentation/dashboard_screen.dart';
import 'package:personelapp2/main.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const PersonelApp(),
      ),
    );
  }

  Future<void> unmountApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('App opens directly on DashboardScreen without login',
      (tester) async {
    await pumpApp(tester);
    expect(find.byType(PersonelApp), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('PersonelApp installs the global notification host',
      (tester) async {
    await pumpApp(tester);

    expect(find.byKey(const Key('app-notification-host')), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('PersonelApp takvimleri Türkçe ve pazartesi başlangıçlı kurar',
      (tester) async {
    await pumpApp(tester);

    final context =
        tester.element(find.byKey(const Key('app-notification-host')));
    final locale = Localizations.localeOf(context);
    final material = MaterialLocalizations.of(context);

    expect(locale, const Locale('tr', 'TR'));
    expect(material.datePickerHelpText, 'Tarih seçin');
    expect(material.cancelButtonLabel, 'İptal');
    expect(material.okButtonLabel, 'Tamam');
    expect(material.firstDayOfWeekIndex, 1);
    await unmountApp(tester);
  });
}
