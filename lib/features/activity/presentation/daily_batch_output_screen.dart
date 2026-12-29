import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_batch_controls_card.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_batch_export_runner.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_batch_group_views.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_output_group_editor_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/monthly_batch_day_edit_sheet.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:personelapp2/features/activity/services/roster_signature_store.dart';

typedef DailyGroupApplyCallback = void Function(
  String groupName,
  List<int> currentIds,
  List<int> previousIds,
);

Future<void> openDailyBatchOutputScreen({
  required BuildContext context,
  required String date,
  int? selectedSquadId,
  required DailyGroupApplyCallback onApplyGroup,
}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DailyBatchOutputScreen(
          initialDate: date,
          selectedSquadId: selectedSquadId,
          onApplyGroup: onApplyGroup,
        ),
      ),
    );

class DailyBatchOutputScreen extends ConsumerStatefulWidget {
  const DailyBatchOutputScreen({
    super.key,
    required this.initialDate,
    this.selectedSquadId,
    required this.onApplyGroup,
  });

  final String initialDate;
  final int? selectedSquadId;
  final DailyGroupApplyCallback onApplyGroup;

  @override
  ConsumerState<DailyBatchOutputScreen> createState() =>
      _DailyBatchOutputScreenState();
}

class _DailyBatchOutputScreenState
    extends ConsumerState<DailyBatchOutputScreen> {
  static final _iso = DateFormat('yyyy-MM-dd');
  final _groupPrefs = const DailyOutputGroupPreferences();
  final _carryoverPrefs = const CarryoverDutyPreferences();
  final _signatureStore = RosterSignatureStore();

  DailyBatchScopeMode _mode = DailyBatchScopeMode.singleDay;
  late DateTime _anchorDay = _iso.parseStrict(widget.initialDate);
  late DateTime _month = DateTime(_anchorDay.year, _anchorDay.month);
  late String _startDate = widget.initialDate;
  late String _endDate = widget.initialDate;

  List<DailyOutputGroup> _groups = const [];
  List<ArchiveRangeGroupPlan> _rangePlans = const [];
  List<RosterSigner> _signers = List.of(heybetRosterSigners);
  int _selectedGroupIndex = 0;
  MonthlyBatchExportFormat _format = MonthlyBatchExportFormat.excelMultiSheet;
  bool _rankOrdered = false;
  bool _loading = true;
  bool _exporting = false;
  String? _error;

  bool get _isSingleDay => _startDate == _endDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<int?> _authorizedTeam() async {
    final session = ref.read(userSessionProvider);
    if (session == null) throw StateError(context.l10n.authSessionUnverified);
    return ref.read(activityRepositoryProvider).requireOutputAuthority(session);
  }

  int _loadGeneration = 0;

  Future<void> _load({int? selectGroupIndex}) async {
    final generation = ++_loadGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await _groupPrefs.loadGroups();
      final carryoverRules = await _carryoverPrefs.loadRules();
      final signers = await _signatureStore.load();
      final team = await _authorizedTeam();
      final plans = await DailyBatchRosterService(ref.read(databaseProvider))
          .buildRangeGroupPlans(
        startDate: _startDate,
        endDate: _endDate,
        groups: groups,
        carryoverRules: carryoverRules,
        authorizedTeamId: team,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted || generation != _loadGeneration) return;
      final targetIndex = selectGroupIndex ?? _selectedGroupIndex;
      setState(() {
        _groups = groups;
        _signers = signers;
        _rangePlans = plans;
        _selectedGroupIndex =
            plans.isEmpty ? 0 : targetIndex.clamp(0, plans.length - 1);
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() { _error = '$e'; _loading = false; });
    }
  }

  void _onModeChanged(DailyBatchScopeMode nextMode) {
    if (nextMode == _mode || _exporting) return;
    if (nextMode == DailyBatchScopeMode.range) { _pickRange(); return; }
    setState(() {
      _mode = nextMode;
      if (nextMode == DailyBatchScopeMode.singleDay) {
        _startDate = _iso.format(_anchorDay);
        _endDate = _startDate;
      } else if (nextMode == DailyBatchScopeMode.month) {
        _month = DateTime(_anchorDay.year, _anchorDay.month);
        _startDate = _iso.format(DateTime(_month.year, _month.month, 1));
        _endDate = _iso.format(DateTime(_month.year, _month.month + 1, 0));
      }
    });
    _load();
  }

  void _shiftPeriod(int delta) {
    if (_exporting) return;
    setState(() {
      if (_mode == DailyBatchScopeMode.singleDay) {
        _anchorDay = DateTime(_anchorDay.year, _anchorDay.month, _anchorDay.day + delta);
        _startDate = _iso.format(_anchorDay);
        _endDate = _startDate;
      } else if (_mode == DailyBatchScopeMode.month) {
        _month = DateTime(_month.year, _month.month + delta);
        _startDate = _iso.format(DateTime(_month.year, _month.month, 1));
        _endDate = _iso.format(DateTime(_month.year, _month.month + 1, 0));
      }
    });
    _load();
  }

  Future<void> _pickRange() async {
    if (_exporting) return;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: _iso.parseStrict(_startDate),
        end: _iso.parseStrict(_endDate),
      ),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _mode = DailyBatchScopeMode.range;
      _startDate = _iso.format(picked.start);
      _endDate = _iso.format(picked.end);
    });
    _load();
  }

  Future<void> _manageGroups() async {
    if (_exporting) return;
    final updated = await showDialog<List<DailyOutputGroup>>(
      context: context,
      builder: (_) => DailyOutputGroupsManagerDialog(initialGroups: _groups),
    );
    if (!mounted || updated == null) return;
    await _groupPrefs.saveGroups(updated);
    if (mounted) await _load();
  }

  Future<void> _addGroupQuick() async {
    if (_exporting) return;
    final created = await showDialog<DailyOutputGroup>(
      context: context,
      builder: (_) => const DailyOutputGroupEditorDialog(),
    );
    if (!mounted || created == null) return;
    final nextGroups = [..._groups, created];
    await _groupPrefs.saveGroups(nextGroups);
    if (mounted) await _load(selectGroupIndex: nextGroups.length - 1);
  }

  void _toggleGroupEnabled(int groupIndex, bool enabled) {
    final next = List<ArchiveRangeGroupPlan>.of(_rangePlans);
    next[groupIndex] = next[groupIndex].copyWith(
      group: next[groupIndex].group.copyWith(enabled: enabled),
    );
    setState(() => _rangePlans = next);
  }

  Future<void> _editDayCards(int groupIndex, int dayIndex) async {
    if (_exporting) return;
    final groupPlan = _rangePlans[groupIndex];
    final dayPlan = groupPlan.dayPlans[dayIndex];
    final updated = await showModalBottomSheet<MonthlyBatchDayPlan>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => MonthlyBatchDayEditSheet(
        showPreviousSection: groupPlan.group.includePreviousDayCarryover,
        plan: MonthlyBatchDayPlan(
          date: dayPlan.date, currentCards: dayPlan.currentCards,
          previousCards: dayPlan.previousCards, selectedCurrentIds: dayPlan.selectedCurrentIds,
          selectedPreviousIds: dayPlan.selectedPreviousIds,
          cardPeople: dayPlan.cardPeople, isCustomized: dayPlan.isCustomized,
        ),
      ),
    );
    if (!mounted || updated == null) return;
    final nextDays = List<DailyBatchGroupPlan>.of(groupPlan.dayPlans)
      ..[dayIndex] = dayPlan.copyWith(
        selectedCurrentIds: updated.selectedCurrentIds,
        selectedPreviousIds: updated.selectedPreviousIds,
        isCustomized: true,
      );
    setState(() {
      _rangePlans = List<ArchiveRangeGroupPlan>.of(_rangePlans)
        ..[groupIndex] = groupPlan.copyWith(dayPlans: nextDays);
    });
  }

  Future<void> _runExport({required bool share}) async {
    if (_exporting || _loading) return;
    setState(() => _exporting = true);
    try {
      final team = await _authorizedTeam();
      if (!mounted) return;
      await DailyBatchExportRunner.run(
        context: context,
        db: ref.read(databaseProvider),
        rangePlans: _rangePlans,
        format: _format,
        signers: _signers,
        rankOrdered: _rankOrdered,
        startDate: _startDate,
        endDate: _endDate,
        authorizedTeamId: team,
        selectedSquadId: widget.selectedSquadId,
        share: share,
      );
    } catch (e) {
      if (mounted) AppNotifications.error('$e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _periodLabel() {
    if (_mode == DailyBatchScopeMode.month) {
      final raw = DateFormat('MMMM yyyy', 'tr').format(_month);
      return raw.isEmpty ? raw : raw[0].toUpperCase() + raw.substring(1);
    }
    if (_mode == DailyBatchScopeMode.singleDay) {
      return DateFormat('d MMMM yyyy', 'tr').format(_anchorDay);
    }
    final s = _iso.parseStrict(_startDate);
    final e = _iso.parseStrict(_endDate);
    return '${DateFormat('d MMM', 'tr').format(s)} - '
        '${DateFormat('d MMM yyyy', 'tr').format(e)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeCount =
        _rangePlans.where((p) => p.group.enabled && p.hasSelection).length;
    final singleFileOutput =
        _format == MonthlyBatchExportFormat.excelMultiSheet &&
            (_isSingleDay || activeCount == 1);
    final selectedGroup = _rangePlans.isEmpty
        ? null
        : _rangePlans[_selectedGroupIndex.clamp(0, _rangePlans.length - 1)];

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.dailyBatchTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: OutlinedButton.icon(
              key: const Key('daily-batch-manage-groups'),
              onPressed: _exporting ? null : _manageGroups,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.tune_outlined, size: 17),
              label: Text(l10n.archiveBatchGroupsButton),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.readableContentWidth,
          ),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DailyBatchScopeHeader(
                        mode: _mode,
                        periodLabel: _periodLabel(),
                        exporting: _exporting,
                        onModeChanged: _onModeChanged,
                        onShiftPeriod: _shiftPeriod,
                        onPickRange: _pickRange,
                      ),
                      const SizedBox(height: 8),
                      DailyBatchControlsCard(
                        activeGroups: activeCount,
                        totalGroups: _rangePlans.length,
                        isSingleDay: _isSingleDay,
                        format: _format,
                        rankOrdered: _rankOrdered,
                        exporting: _exporting,
                        onFormatChanged: (f) => setState(() => _format = f),
                        onRankOrderChanged: (v) =>
                            setState(() => _rankOrdered = v),
                      ),
                      if (!_isSingleDay && _rangePlans.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        DailyBatchGroupTabs(
                          rangePlans: _rangePlans,
                          selectedIndex: _selectedGroupIndex,
                          exporting: _exporting,
                          onSelectGroup: (i) =>
                              setState(() => _selectedGroupIndex = i),
                          onToggleEnabled: _toggleGroupEnabled,
                          onAddGroup: _addGroupQuick,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
                  ),
                )
              else if (_isSingleDay)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverList.separated(
                    itemCount: _rangePlans.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      if (i == _rangePlans.length) {
                        return OutlinedButton.icon(
                          key: const Key('daily-batch-add-group-btn'),
                          onPressed: _exporting ? null : _addGroupQuick,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.dailyBatchAddGroup),
                        );
                      }
                      final gp = _rangePlans[i];
                      final day = gp.dayPlans.single;
                      return DailyBatchSingleDayGroupCard(
                        index: i,
                        groupPlan: gp,
                        exporting: _exporting,
                        onToggleEnabled: (v) => _toggleGroupEnabled(i, v),
                        onEditCards: () => _editDayCards(i, 0),
                        onApplySelection: _startDate == widget.initialDate
                            ? () {
                                Navigator.of(context).pop();
                                widget.onApplyGroup(
                                  gp.group.name,
                                  day.selectedCurrentIds,
                                  day.selectedPreviousIds,
                                );
                              }
                            : null,
                      );
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverList.separated(
                    itemCount: selectedGroup?.dayPlans.length ?? 0,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, dayIdx) => DailyBatchRangeDayTile(
                      plan: selectedGroup!.dayPlans[dayIdx],
                      onEdit: _exporting
                          ? null
                          : () => _editDayCards(
                                _selectedGroupIndex,
                                dayIdx,
                              ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NizamStickyActionBar(
        child: Row(
          children: [
            if (DailyBatchExportRunner.canSaveToDevice) ...[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('daily-batch-save'),
                  onPressed: _exporting || _loading || activeCount == 0
                      ? null
                      : () => _runExport(share: false),
                  icon: const Icon(Icons.download_outlined),
                  label: Text(
                    singleFileOutput
                        ? l10n.monthlyBatchSaveSingleExcelAction
                        : l10n.monthlyBatchSaveFolderAction,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: FilledButton.icon(
                key: const Key('daily-batch-share'),
                onPressed: _exporting || _loading || activeCount == 0
                    ? null
                    : () => _runExport(share: true),
                icon: _exporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(
                  singleFileOutput
                      ? l10n.monthlyBatchShareSingleExcelAction
                      : l10n.dailyBatchShareFilesAction,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
