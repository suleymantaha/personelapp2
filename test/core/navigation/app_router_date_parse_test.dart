import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/navigation/app_router.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const session = UserSessionState(username: 'admin', role: UserRole.admin);

  testWidgets(
      'temgundrapForm ignores rollover and timestamp date query parameters',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    final router = createAppRouter(session: session);
    addTearDown(router.dispose);
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userSessionProvider.overrideWith((ref) => session),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    router.push('${AppRoutes.temgundrapForm}?date=2026-02-30');
    await tester.pumpAndSettle();
    var screen = tester.widget<TemgundrapFormScreen>(
      find.byType(TemgundrapFormScreen),
    );
    expect(screen.initialDate, isNull);

    router.push('${AppRoutes.temgundrapForm}?date=2026-08-10T12:00:00Z');
    await tester.pumpAndSettle();
    screen = tester.widget<TemgundrapFormScreen>(
      find.byType(TemgundrapFormScreen),
    );
    expect(screen.initialDate, isNull);

    router.push('${AppRoutes.temgundrapForm}?date=2026-08-10');
    await tester.pumpAndSettle();
    screen = tester.widget<TemgundrapFormScreen>(
      find.byType(TemgundrapFormScreen),
    );
    expect(screen.initialDate, DateTime(2026, 8, 10));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
