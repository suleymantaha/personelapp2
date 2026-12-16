import 'widgets/team_selection_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_detail_sheet.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';

typedef ActivityDetailActions = Widget Function(BuildContext, WidgetRef,
    GunlukFaaliyetTableData, List<FaaliyetPersonelAtamaTableData>);

/// A route owns the activity context; live database streams keep edits current.
class ActivityDetailScreen extends ConsumerStatefulWidget {
  const ActivityDetailScreen(
      {super.key,
      required this.activityId,
      required this.actionsBuilder,
      this.selectedSquadId,
      this.initialActivity,
      this.initialAssignments});
  final int activityId;
  final int? selectedSquadId;
  final ActivityDetailActions actionsBuilder;
  final GunlukFaaliyetTableData? initialActivity;
  final List<FaaliyetPersonelAtamaTableData>? initialAssignments;

  @override
  ConsumerState<ActivityDetailScreen> createState() =>
      _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends ConsumerState<ActivityDetailScreen> {
  Widget? _toolbar;
  late Stream<GunlukFaaliyetTableData?> _activityStream;
  late Stream<List<FaaliyetPersonelAtamaTableData>> _assignmentsStream;

  @override
  void initState() {
    super.initState();
    _createStreams();
  }

  @override
  void didUpdateWidget(covariant ActivityDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activityId != widget.activityId) {
      _createStreams();
    }
  }

  void _createStreams() {
    final db = ref.read(databaseProvider);
    _activityStream = (db.select(db.gunlukFaaliyetTable)
          ..where((t) => t.id.equals(widget.activityId)))
        .watchSingleOrNull();
    _assignmentsStream = (db.select(db.faaliyetPersonelAtamaTable)
          ..where((t) => t.faaliyetId.equals(widget.activityId)))
        .watch();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<GunlukFaaliyetTableData?>(
      stream: _activityStream,
      initialData: widget.initialActivity,
      builder: (context, activitySnapshot) {
        final activity = activitySnapshot.data;
        if (activity == null) {
          return Scaffold(
              appBar: AppBar(),
              body: Center(
                  child: Text(activitySnapshot.connectionState ==
                          ConnectionState.waiting
                      ? context.l10n.activityDetailLoading
                      : context.l10n.activityDetailNotFound)));
        }
        return StreamBuilder<List<FaaliyetPersonelAtamaTableData>>(
          stream: _assignmentsStream,
          initialData: widget.initialAssignments,
          builder: (context, snapshot) =>
              NotificationListener<TeamSelectionNotification>(
                  onNotification: (n) {
                    setState(() => _toolbar = n.toolbar);
                    return true;
                  },
                  child: Scaffold(
                    key: const Key('activity-detail-screen'),
                    appBar: AppBar(title: Text(activity.faaliyetAdi), actions: [
                      if (_toolbar == null &&
                          ref.watch(userSessionProvider)?.isAdmin == true)
                        widget.actionsBuilder(
                            context, ref, activity, snapshot.data ?? []),
                    ]),
                    bottomNavigationBar: _toolbar,
                    body: SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSpacing.readableContentWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _ActivityDetailHeroCard(
                                  activity: activity,
                                  assignments: snapshot.data ?? const [],
                                ),
                                const SizedBox(height: 12),
                                ActivityAssignmentDetails(
                                    activity: activity,
                                    assignments: snapshot.data ?? [],
                                    selectedSquadId: widget.selectedSquadId,
                                    usePersistentToolbar: true,
                                    selectionActive: _toolbar != null),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )),
        );
      },
    );
  }
}

class _ActivityDetailHeroCard extends StatelessWidget {
  const _ActivityDetailHeroCard({
    required this.activity,
    required this.assignments,
  });

  final GunlukFaaliyetTableData activity;
  final List<FaaliyetPersonelAtamaTableData> assignments;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final dutyColor =
        DutyColorPalette.colorFor(activity.faaliyetAdi, isDark: dark);
    final teamCount = assignments.map((a) => a.gorevTimId).toSet().length;
    final peopleCount = assignments.map((a) => a.personelId).toSet().length;
    final pendingCount = assignments
        .where((a) => a.durum == AssignmentStatus.beklemede)
        .length;
    final rejectedCount = assignments
        .where((a) => a.durum == AssignmentStatus.reddedildi)
        .length;

    return DutyAccentCard(
      dutyName: activity.faaliyetAdi,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: dutyColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DateFormat('d MMMM yyyy', 'tr')
                      .format(DateTime.parse(activity.tarih)),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              ArchiveMetricPill(
                label: activity.faaliyetAdi,
                color: dutyColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ArchiveMetricPill(
                icon: Icons.groups_outlined,
                label: context.l10n.activityTeamPersonnelCountSummary(
                  teamCount,
                  peopleCount,
                ),
              ),
              if (pendingCount > 0)
                ArchiveMetricPill(
                  icon: Icons.schedule_rounded,
                  label: context.l10n.activityCardPendingBadge(pendingCount),
                  color: context.pendingColor,
                ),
              if (rejectedCount > 0)
                ArchiveMetricPill(
                  icon: Icons.cancel_outlined,
                  label: context.l10n.activityCardRejectedBadge(rejectedCount),
                  color: context.rejectedColor,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
