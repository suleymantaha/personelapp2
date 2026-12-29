import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';

void main() {
  testWidgets(
      'TurkishFlagWatermarkBackground updates cleanly on enableBreathing and disableAnimations changes',
      (tester) async {
    Future<void> pumpHost({
      required bool enableBreathing,
      required bool disableAnimations,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.militaryTheme,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: TurkishFlagWatermarkBackground(
              enableBreathing: enableBreathing,
              child: const Text('Content'),
            ),
          ),
        ),
      );
    }

    await pumpHost(enableBreathing: true, disableAnimations: false);
    expect(find.text('Content'), findsOneWidget);

    await pumpHost(enableBreathing: false, disableAnimations: false);
    await tester.pump();
    expect(tester.takeException(), isNull);

    await pumpHost(enableBreathing: true, disableAnimations: true);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
