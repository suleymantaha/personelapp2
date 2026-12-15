import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class StartupFailure extends StatelessWidget {
  const StartupFailure({super.key, required this.storageUnavailable});

  final bool storageUnavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    return MaterialApp(
      title: l10n.appTitle,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(
                storageUnavailable
                    ? l10n.startupStorageUnavailableMessage
                    : l10n.startupGenericFailureMessage,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
