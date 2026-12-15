import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_activity_converter.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_description_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_description_templates.dart';

void main() {
  const templates = TemgundrapDescriptionTemplates({
    'EĞİTİM': ['Hazır açıklama'],
    'BAKIM': ['İlk açıklama', 'İkinci açıklama'],
  });

  test('uses the single template across Turkish case and whitespace', () {
    expect(templates.optionsFor([' eğitim ', 'EĞİTİM']), ['Hazır açıklama']);
  });

  test('offers distinct choices for duplicate templates but never guesses', () {
    expect(
        templates.optionsFor(['BAKIM']), ['İlk açıklama', 'İkinci açıklama']);
    expect(templates.optionsFor(['BAKIM', 'EĞİTİM']), isEmpty);
    expect(templates.optionsFor(['BELİRSİZ']), isEmpty);
    expect(templates.optionsFor(['EĞİTİM', '']), isEmpty);
    expect(templates.optionsFor([]), isEmpty);
  });

  testWidgets(
      'stored templates auto-fill, ask and fall back by assignment type',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = TemgundrapRepository();
    await repo.saveDescriptionTemplates(templates.entries);
    expect(await repo.getDescriptionTemplates(), templates.entries);

    final activities = [
      for (var i = 1; i <= 3; i++)
        GunlukFaaliyetTableData(
          id: i,
          faaliyetAdi: 'Sentetik kart $i',
          tarih: '2026-12-01',
          olusturanKullanici: 'test',
          olusturmaTarihi: '2026-12-01',
        ),
    ];
    final assignments = [
      for (final (i, type) in [(1, 'EĞİTİM'), (2, 'BAKIM'), (3, 'BİLİNMİYOR')])
        FaaliyetPersonelAtamaTableData(
          id: i,
          faaliyetId: i,
          personelId: 1,
          gorevVeyaIzin: type,
          durum: 'onaylandi',
        ),
    ];
    Map<int, String>? selected;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('tr'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await pickTemgundrapDescriptions(
                  context,
                  activities: activities,
                  assignments: assignments,
                );
              },
              child: const Text('Başlat'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Başlat'));
    await tester.pumpAndSettle();
    expect(find.text('Matbu açıklama: Sentetik kart 2'), findsOneWidget);
    expect(find.text('Hazır açıklama'), findsNothing);
    await tester.tap(find.text('İkinci açıklama'));
    await tester.pumpAndSettle();
    expect(selected, {1: 'Hazır açıklama', 2: 'İkinci açıklama'});
    final operations = TemgundrapActivityConverter.convertAll(
      activities: activities,
      allAssignments: assignments,
      personnelMap: {},
      descriptions: selected!,
    );
    expect(operations.map((op) => op.description),
        ['Hazır açıklama', 'İkinci açıklama', 'Sentetik kart 3']);
    expect(
        TemgundrapActivityConverter.isAlreadyImported(
            activities.first, operations),
        isTrue);

    await tester.tap(find.text('Başlat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aktarımı iptal et'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });
}
