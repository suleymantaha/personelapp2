import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_activity_converter.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_description_picker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapImportActivitiesDialog extends ConsumerStatefulWidget {
  const TemgundrapImportActivitiesDialog({
    super.key,
    required this.initialDate,
    this.existingOperations = const [],
  });

  final DateTime initialDate;
  final List<TemgundrapOperation> existingOperations;

  @override
  ConsumerState<TemgundrapImportActivitiesDialog> createState() =>
      _TemgundrapImportActivitiesDialogState();
}

class _TemgundrapImportActivitiesDialogState
    extends ConsumerState<TemgundrapImportActivitiesDialog> {
  late DateTime _selectedDate;
  bool _loading = true;
  Object? _loadError;
  int _loadRevision = 0;
  List<GunlukFaaliyetTableData> _activities = [];
  List<FaaliyetPersonelAtamaTableData> _assignments = [];
  bool _submitting = false;
  final Set<int> _selectedActivityIds = {};

  bool _isActivityAlreadyAdded(GunlukFaaliyetTableData act) =>
      TemgundrapActivityConverter.isAlreadyImported(
          act, widget.existingOperations);

  List<GunlukFaaliyetTableData> get _availableActivities =>
      _activities.where((act) => !_isActivityAlreadyAdded(act)).toList();

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final revision = ++_loadRevision;
    setState(() {
      _loading = true;
      _loadError = null;
      _activities = [];
      _assignments = [];
      _selectedActivityIds.clear();
    });
    final db = ref.read(databaseProvider);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    try {
      final activities = await (db.select(db.gunlukFaaliyetTable)
            ..where((tbl) => tbl.tarih.equals(dateStr)))
          .get();

      final actIds = activities.map((a) => a.id).toSet();
      List<FaaliyetPersonelAtamaTableData> assignments = [];
      if (actIds.isNotEmpty) {
        assignments = await (db.select(db.faaliyetPersonelAtamaTable)
              ..where((tbl) => tbl.faaliyetId.isIn(actIds)))
            .get();
      }

      if (!mounted) return;
      final actor = ref.read(userSessionProvider);
      if (actor == null) throw StateError(context.l10n.authSessionUnverified);
      final snapshot =
          await ref.read(activityRepositoryProvider).loadOutputSnapshot(
                actor: actor,
                sources: activities,
                selectedAssignmentIds: assignments.map((a) => a.id),
              );

      if (!mounted || revision != _loadRevision) return;
      setState(() {
        _activities = snapshot.operationalActivities;
        _assignments = snapshot.assignments;
        _selectedActivityIds.clear();
        // Default: only select activities that have NOT been imported yet
        for (final act in _activities) {
          if (!_isActivityAlreadyAdded(act)) {
            _selectedActivityIds.add(act.id);
          }
        }
        _loading = false;
      });
    } catch (e, st) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: e, stack: st, library: 'temgundrap',
        context: ErrorDescription('loading TEMGUNDRAP import activities'),
      ));
      if (mounted && revision == _loadRevision) {
        setState(() { _loadError = e; _loading = false; });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
      await _loadActivities();
    }
  }

  void _toggleAll() {
    setState(() {
      if (_selectedActivityIds.length == _availableActivities.length) {
        _selectedActivityIds.clear();
      } else {
        _selectedActivityIds.addAll(_availableActivities.map((a) => a.id));
      }
    });
  }

  Future<void> _submit() async {
    if (_submitting || _loading) return;
    final selectedActivities = _availableActivities
        .where((a) => _selectedActivityIds.contains(a.id))
        .toList();
    if (selectedActivities.isEmpty) return;

    final selectedAssignments = _assignments
        .where((a) => _selectedActivityIds.contains(a.faaliyetId))
        .toList();

    setState(() => _submitting = true);
    try {
      if (!mounted) return;
      final actor = ref.read(userSessionProvider);
      if (actor == null) throw StateError(context.l10n.authSessionUnverified);
      final snapshot =
          await ref.read(activityRepositoryProvider).loadOutputSnapshot(
                actor: actor,
                sources: selectedActivities,
                selectedAssignmentIds: selectedAssignments.map((a) => a.id),
              );
      if (!mounted) return;
      final descriptions = await pickTemgundrapDescriptions(
        context,
        activities: snapshot.operationalActivities,
        assignments: snapshot.assignments,
      );
      if (descriptions == null || !mounted) return;
      final operations = TemgundrapActivityConverter.convertAll(
        activities: snapshot.operationalActivities,
        allAssignments: snapshot.assignments,
        personnelMap: snapshot.personnelMap,
        descriptions: descriptions,
      );
      if (mounted) Navigator.pop(context, operations);
    } catch (error) {
      if (mounted) AppNotifications.error('$error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateDisplay = DateFormat('dd.MM.yyyy').format(_selectedDate);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.playlist_add_check_rounded),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.temgundrapImportDialogTitle)),
          ]),
          TextButton.icon(
            icon: const Icon(Icons.calendar_month, size: 18),
            label: Text(dateDisplay),
            onPressed: _submitting ? null : _pickDate,
          ),
        ],
      ),
      content: SizedBox(
        width: (MediaQuery.sizeOf(context).width - 64).clamp(280.0, 600.0),
        height: (MediaQuery.sizeOf(context).height * 0.54).clamp(260.0, 420.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: Theme.of(context).colorScheme.error),
                        const SizedBox(height: 12),
                        Text('${l10n.commonError}: $_loadError',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _loadActivities,
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.commonRetry),
                        ),
                      ],
                    ),
                  )
                : _activities.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.temgundrapImportDialogNoActivities,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.temgundrapImportDialogSubtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: _availableActivities.isEmpty
                                ? null
                                : _toggleAll,
                            child: Text(
                              _availableActivities.isNotEmpty &&
                                      _selectedActivityIds.length ==
                                          _availableActivities.length
                                  ? l10n.commonDeselectAllTitle
                                  : l10n.commonSelectAllTitle,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _activities.length,
                          itemBuilder: (context, index) {
                            final act = _activities[index];
                            final isSelected =
                                _selectedActivityIds.contains(act.id);
                            final personCount = _assignments
                                .where((a) => a.faaliyetId == act.id)
                                .length;
                            final isAdded = _isActivityAlreadyAdded(act);

                            return CheckboxListTile(
                              key: Key('activity-import-${act.id}'),
                              value: isSelected,
                              title: Text(
                                act.faaliyetAdi,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isAdded && !isSelected
                                      ? Theme.of(context).colorScheme.onSurfaceVariant
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                isAdded
                                    ? l10n.temgundrapImportPersonnelAssignedAlreadyAdded(
                                        personCount,
                                      )
                                    : l10n.temgundrapImportPersonnelAssigned(
                                        personCount,
                                      ),
                                style: TextStyle(
                                  color: isAdded ? Theme.of(context).colorScheme.primary : null,
                                ),
                              ),
                              onChanged: isAdded
                                  ? null
                                  : (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedActivityIds.add(act.id);
                                        } else {
                                          _selectedActivityIds.remove(act.id);
                                        }
                                      });
                                    },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('submit-import-activities'),
          onPressed: _loading || _selectedActivityIds.isEmpty || _submitting
              ? null
              : _submit,
          child: Text(
            l10n.temgundrapImportDialogSubmit(_selectedActivityIds.length),
          ),
        ),
      ],
    );
  }
}
