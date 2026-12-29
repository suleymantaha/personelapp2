import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import '../../domain/period_duty_ledger.dart';
import '../../domain/team_analytics.dart';

Future<void> openAnalyticsTeamCalendar(
  BuildContext context, {
  required LedgerTeamRow team,
  required String periodStart,
}) =>
    openAnalyticsTeamCalendarById(
      context,
      teamId: team.teamId,
      teamName: team.teamName,
      periodStart: periodStart,
    );

Future<void> openAnalyticsTeamCalendarById(
  BuildContext context, {
  required int teamId,
  required String teamName,
  required String periodStart,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    final session = container.read(userSessionProvider);
    if (session?.isAdmin != true) {
      final allowed = session == null
          ? null
          : await container
              .read(personnelRepositoryProvider)
              .currentCommanderTeam(session.username);
      if (allowed != teamId) return;
    }
    if (!context.mounted) return;
    final d = analyticsDate(periodStart);
    final calendar = await container
        .read(matrixRepositoryProvider)
        .getTeamMonthlyCalendar(
          timId: teamId,
          timAdi: teamName,
          year: d.year,
          month: d.month,
        );
    if (!context.mounted) return;
    await TeamDutyCalendarModal.show(context, calendarData: calendar);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.personnelXOpenTeamCalendarFailed(e.toString()),
          ),
        ),
      );
    }
  }
}
