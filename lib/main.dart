import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/database/connection/storage_unavailable.dart';
import 'package:personelapp2/core/database/startup_database.dart';
import 'package:personelapp2/core/widgets/startup_failure.dart';
import 'package:personelapp2/core/navigation/app_router.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/services/session_storage.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');

  final database = AppDatabase();
  final error = await prepareDatabase(database);
  if (error != null) {
    runApp(StartupFailure(storageUnavailable: error is StorageUnavailable));
    return;
  }

  final savedThemeMode = await SessionStorage.loadThemeMode();
  final initialSession = await SessionStorage.loadValidatedSession(database) ??
      UserSessionState.defaultAdmin;

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        themeModeProvider.overrideWith((ref) => savedThemeMode),
        userSessionProvider.overrideWith((ref) => initialSession),
      ],
      child: const PersonelApp(),
    ),
  );
}

class PersonelApp extends ConsumerWidget {
  const PersonelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ??
          lookupAppLocalizations(const Locale('tr')).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.militaryTheme,
      darkTheme: AppTheme.darkMilitaryTheme,
      themeMode: themeMode,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
