import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_routes.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_management_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar.dart';
import '../domain/x_day_summary.dart';
import 'team_analytics_provider.dart';

/// Opens a bottom sheet showing the full interactive monthly matrix calendar
/// for a single person directly inside the analytics screen, including all
/// matrix management actions (add/edit/remove duty/leave, drag-drop, batch).
class PersonnelCalendarSheet extends ConsumerStatefulWidget {
  const PersonnelCalendarSheet({
    super.key,
    required this.personSummary,
    required this.initialMonth,
  });

  final PersonnelXRow personSummary;
  final DateTime initialMonth;

  static Future<void> show(
    BuildContext context, {
    required PersonnelXRow personSummary,
    required DateTime initialMonth,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => PersonnelCalendarSheet(
          personSummary: personSummary,
          initialMonth: initialMonth,
        ),
      );

  @override
  ConsumerState<PersonnelCalendarSheet> createState() =>
      _PersonnelCalendarSheetState();
}

class _PersonnelCalendarSheetState
    extends ConsumerState<PersonnelCalendarSheet> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = DateTime(widget.initialMonth.year, widget.initialMonth.month);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  UserSessionState? _effectiveSession() {
    final stored = ref.read(userSessionProvider);
    if (stored == null || stored.isAdmin) return stored;
    final authorizedTeam = ref.read(commanderAuthorityProvider).valueOrNull;
    return UserSessionState(
      username: stored.username,
      role: stored.role,
      timId: authorizedTeam,
    );
  }

  Future<void> _openDaySheet(
    PersonelTableData person,
    int day,
    MatrixDayCell? cell,
    Map<int, MatrixDayCell> statusByDay,
  ) async {
    await MatrixDayManagementSheet.show(
      context,
      person: person,
      date: DateTime(_month.year, _month.month, day),
      cell: cell,
      session: _effectiveSession(),
      statusByDay: statusByDay,
    );
    if (mounted) {
      ref.invalidate(teamAnalyticsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final yearMonth = DateFormat('yyyy-MM').format(_month);
    final monthLabel = DateFormat.localeExists('tr_TR')
        ? DateFormat('MMMM yyyy', 'tr_TR').format(_month)
        : DateFormat('MM.yyyy').format(_month);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;

    final personnelAsync = ref.watch(historicalPersonnelProvider);
    final matrixAsync = ref.watch(monthlyMatrixProvider(yearMonth));
    final stored = ref.watch(userSessionProvider);
    final authorizedTeam = stored != null && !stored.isAdmin
        ? ref.watch(commanderAuthorityProvider).valueOrNull
        : null;
    final session = stored != null && !stored.isAdmin
        ? UserSessionState(
            username: stored.username,
            role: stored.role,
            timId: authorizedTeam,
          )
        : stored;

    final person = personnelAsync.valueOrNull
        ?.where((p) => p.id == widget.personSummary.personnelId)
        .firstOrNull;
    final statusByDay =
        matrixAsync.valueOrNull?[widget.personSummary.personnelId] ??
            const <int, MatrixDayCell>{};
    final monthXCount =
        statusByDay.values.where((c) => c.displayCode == 'X').length;

    final monthDuties = <String>{
      for (final cell in statusByDay.values)
        if (cell.displayCode == 'X')
          for (final e in cell.entries)
            if (DutyOrLeaveType.isApprovedOperationalDuty(
              e.duty,
              e.assignmentStatus,
            ))
              e.duty,
    }.toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.personSummary.personnelName,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.personSummary.teamName,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.analyticsXCountValue('$monthXCount'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.monthlyPeriodPreviousMonthTooltip,
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    monthLabel,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: l10n.monthlyPeriodNextMonthTooltip,
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          if (monthDuties.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < monthDuties.length; i++)
                    Builder(builder: (context) {
                      final duty = monthDuties[i];
                      final color =
                          DutyColorPalette.colorFor(duty, isDark: isDark);
                      final textColor = isDark
                          ? Color.lerp(color, Colors.white, 0.45)!
                          : Color.lerp(color, Colors.black, 0.30)!;
                      return Padding(
                        padding: EdgeInsets.only(
                          right: i == monthDuties.length - 1 ? 0 : 6,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(
                              alpha: isDark ? 0.18 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.withValues(
                                alpha: isDark ? 0.50 : 0.40,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                duty,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (personnelAsync.isLoading || matrixAsync.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (person == null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.personnelCalendarNotFound),
            )
          else
            MatrixInteractiveCalendar(
              key: ValueKey(
                'analytics-cal-${person.id}-${_month.year}-${_month.month}',
              ),
              person: person,
              selectedMonth: _month,
              daysInMonth: daysInMonth,
              statusByDay: statusByDay,
              session: session,
              onTapDay: (day, cell) =>
                  _openDaySheet(person, day, cell, statusByDay),
            ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                final router = GoRouter.maybeOf(context);
                Navigator.of(context).pop();
                router?.push(AppRoutes.monthlyMatrix);
              },
              icon: const Icon(Icons.grid_on_rounded, size: 16),
              label: Text(l10n.personnelCalendarOpenFullMatrix),
            ),
          ),
        ],
      ),
    );
  }
}
