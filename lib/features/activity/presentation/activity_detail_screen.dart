import 'widgets/team_selection_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_detail_sheet.dart';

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                              DateFormat('d MMMM yyyy', 'tr')
                                  .format(DateTime.parse(activity.tarih)),
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          ActivityAssignmentDetails(
                              activity: activity,
                              assignments: snapshot.data ?? [],
                              selectedSquadId: widget.selectedSquadId,
                              usePersistentToolbar: true,
                              selectionActive: _toolbar != null),
                        ],
                      ),
                    )),
                  )),
        );
      },
    );
  }
}
