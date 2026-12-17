import 'package:personelapp2/features/analytics/presentation/team_analytics_screen.dart';
import 'package:personelapp2/features/watch_roster/presentation/watch_roster_screen.dart';
import 'package:flutter/foundation.dart' show Listenable, ValueNotifier;
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/navigation/app_routes.dart';
import 'package:personelapp2/core/navigation/missing_route_extra.dart';
import 'package:personelapp2/core/navigation/session_extra_codec.dart';
import 'package:personelapp2/core/notifications/app_notification_host.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/activity_archive_screen.dart';
import 'package:personelapp2/features/activity/presentation/activity_assignment_preview_screen.dart';
import 'package:personelapp2/features/activity/presentation/activity_form_screen.dart';
import 'package:personelapp2/features/activity/presentation/monthly_batch_output_screen.dart';
import 'package:personelapp2/features/activity/presentation/pending_approvals_screen.dart';
import 'package:personelapp2/features/activity/presentation/roster_output_preview_screen.dart';
import 'package:personelapp2/features/activity/presentation/roster_output_screen.dart';
import 'package:personelapp2/features/dashboard/presentation/dashboard_screen.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_screen.dart';
import 'package:personelapp2/features/personnel/presentation/personnel_management_screen.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_form_screen.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_preview_screen.dart';
import 'package:personelapp2/features/temgundrap/presentation/temgundrap_screen.dart';

export 'app_navigator.dart';
export 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ValueNotifier<UserSessionState?>(
    ref.read(userSessionProvider),
  );
  ref.listen<UserSessionState?>(userSessionProvider, (_, next) {
    refreshListenable.value = next;
  });
  final router = createAppRouter(
    sessionReader: () => ref.read(userSessionProvider),
    refreshListenable: refreshListenable,
  );
  ref.onDispose(() {
    router.dispose();
    refreshListenable.dispose();
  });
  return router;
});

GoRouter createAppRouter({
  UserSessionState? session,
  UserSessionState? Function()? sessionReader,
  Listenable? refreshListenable,
}) {
  const adminOnlyRoutes = <String>{AppRoutes.pendingApprovals};

  return GoRouter(
    extraCodec: SessionExtraCodec(),
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final currentSession = sessionReader != null ? sessionReader() : session;
      final location = state.matchedLocation;

      if (adminOnlyRoutes.contains(location) &&
          currentSession?.isAdmin != true) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppNotificationHost(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.activityForm,
            builder: (context, state) {
              final dateStr = state.uri.queryParameters['date'];
              final parsedDate = dateStr != null &&
                      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateStr)
                  ? DateTime.tryParse(dateStr)
                  : null;
              final template = state.uri.queryParameters['template'];
              return ActivityFormScreen(
                initialDate: parsedDate,
                initialActivityName: template,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.activityAssignmentPreview,
            redirect: (context, state) {
              final args = state.extra;
              if (args is! ActivityAssignmentPreviewArgs ||
                  args.isActive?.call() == false) {
                return AppRoutes.dashboard;
              }
              return null;
            },
            builder: (context, state) {
              final args = state.extra;
              if (args is! ActivityAssignmentPreviewArgs ||
                  args.isActive?.call() == false) {
                return const MissingRouteExtra(location: AppRoutes.dashboard);
              }
              return ActivityAssignmentPreviewScreen(
                activityName: args.activityName,
                date: args.date,
                preview: args.preview,
                requiresAdminApproval: args.requiresAdminApproval,
                onConfirm: args.onConfirm,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.pendingApprovals,
            builder: (context, state) => const PendingApprovalsScreen(),
          ),
          GoRoute(
            path: AppRoutes.personnelManagement,
            builder: (context, state) => const PersonnelManagementScreen(),
          ),
          GoRoute(
            path: AppRoutes.teamAnalytics,
            builder: (context, state) => const TeamAnalyticsScreen(),
          ),
          GoRoute(
            path: AppRoutes.watchRoster,
            builder: (context, state) {
              final month = state.uri.queryParameters['month'];
              final parsed = month != null &&
                      RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)
                  ? DateTime.tryParse('$month-01')
                  : null;
              return WatchRosterScreen(
                  initialMonth: parsed != null &&
                          parsed.year >= 1900 &&
                          parsed.year <= 9998
                      ? parsed
                      : null);
            },
          ),
          GoRoute(
            path: AppRoutes.monthlyMatrix,
            builder: (context, state) {
              final tab = state.uri.queryParameters['tab'] == 'x' ? 1 : 0;
              return MonthlyMatrixScreen(initialTab: tab);
            },
          ),
          GoRoute(
            path: AppRoutes.activityArchive,
            builder: (context, state) => const ActivityArchiveScreen(),
          ),
          GoRoute(
            path: AppRoutes.rosterOutput,
            builder: (context, state) {
              final initialDate = state.uri.queryParameters['date'] ??
                  DateFormat('yyyy-MM-dd').format(DateTime.now());
              final squadIdStr = state.uri.queryParameters['squadId'];
              final selectedSquadId =
                  squadIdStr != null ? int.tryParse(squadIdStr) : null;
              return RosterOutputScreen(
                initialDate: initialDate,
                selectedSquadId: selectedSquadId,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.monthlyBatchOutput,
            builder: (context, state) {
              final month = state.uri.queryParameters['month'];
              final squadIdStr = state.uri.queryParameters['squadId'];
              final selectedSquadId =
                  squadIdStr != null ? int.tryParse(squadIdStr) : null;
              return MonthlyBatchOutputScreen(
                initialYearMonth: month,
                selectedSquadId: selectedSquadId,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.rosterOutputPreview,
            redirect: (context, state) {
              if (state.extra is! RosterOutputPreviewArgs) {
                return AppRoutes.rosterOutput;
              }
              return null;
            },
            builder: (context, state) {
              final args = state.extra;
              if (args is! RosterOutputPreviewArgs) {
                return const MissingRouteExtra(
                    location: AppRoutes.rosterOutput);
              }
              return RosterOutputPreviewScreen(
                date: args.date,
                sources: args.sources,
                rows: args.rows,
                loadRows: args.loadRows,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.temgundrap,
            builder: (context, state) => const TemgundrapScreen(),
          ),
          GoRoute(
            path: AppRoutes.temgundrapForm,
            builder: (context, state) => TemgundrapFormScreen(
              initialDocument: state.extra is TemgundrapDocument
                  ? state.extra as TemgundrapDocument
                  : null,
              initialDate: DateTime.tryParse(
                state.uri.queryParameters['date'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.temgundrapPreview,
            redirect: (context, state) {
              if (state.extra is! TemgundrapDocument) {
                return AppRoutes.temgundrap;
              }
              return null;
            },
            builder: (context, state) {
              final document = state.extra;
              if (document is! TemgundrapDocument) {
                return const MissingRouteExtra(location: AppRoutes.temgundrap);
              }
              return TemgundrapPreviewScreen(document: document);
            },
          ),
        ],
      ),
    ],
  );
}
