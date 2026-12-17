import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/activity_assignment_order.dart';
import 'package:personelapp2/features/activity/domain/archive_manual_order.dart';
import 'package:personelapp2/features/activity/presentation/daily_batch_output_screen.dart';
import 'package:personelapp2/features/activity/presentation/widgets/activity_summary_card.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_activity_list.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_app_bar.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_export_sheet.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_selection_bar.dart';
import 'package:personelapp2/features/activity/services/activity_order_preferences.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_image_exporter.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_activity_converter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_description_picker.dart';

part 'activity_archive_actions.dart';

class ActivityArchiveScreen extends ConsumerStatefulWidget {
  const ActivityArchiveScreen({super.key});

  @override
  ConsumerState<ActivityArchiveScreen> createState() =>
      _ActivityArchiveScreenState();
}

class _ActivityArchiveScreenState extends ConsumerState<ActivityArchiveScreen>
    with WidgetsBindingObserver {
  DateTime _selectedDateFilter = DateTime.now();
  int? _selectedSquadFilter;
  final Set<int> _selectedActivityIds = {};
  bool _selectionMode = false;
  bool _reorderMode = false;

  static const ActivityOrderPreferences _orderPreferences =
      ActivityOrderPreferences();
  String? _loadedOrderDate;
  List<int> _manualOrder = const [];

  void _updateState(VoidCallback callback) => setState(callback);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadManualOrder(DateFormat('yyyy-MM-dd').format(_selectedDateFilter));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    ref.invalidate(filteredActivitiesProvider);
    ref.invalidate(allPersonnelProvider);
    ref.invalidate(allSquadsProvider);
  }

  void _changeSelectedDate(DateTime date) {
    setState(() {
      _selectedDateFilter = date;
      _reorderMode = false;
    });
    _loadManualOrder(DateFormat('yyyy-MM-dd').format(date));
  }

  int _manualOrderGeneration = 0;

  Future<void> _loadManualOrder(String date) async {
    final gen = ++_manualOrderGeneration;
    List<int> order;
    try { order = await _orderPreferences.loadOrder(date); } on Object { order = const []; }
    if (!mounted || gen != _manualOrderGeneration) return;
    setState(() { _loadedOrderDate = date; _manualOrder = order; });
  }

  List<GunlukFaaliyetTableData> _applyManualOrder(
    List<GunlukFaaliyetTableData> activities,
    String date,
  ) =>
      _loadedOrderDate != date
          ? activities
          : applyActivityManualOrder(activities, _manualOrder);

  Future<void> _handleReorder(
    List<GunlukFaaliyetTableData> activities,
    String date,
    int oldIndex,
    int newIndex,
  ) async {
    final ids = reorderActivityIds(activities, oldIndex, newIndex);
    setState(() {
      _loadedOrderDate = date;
      _manualOrder = ids;
    });
    try {
      await _orderPreferences.saveOrder(date, ids);
    } on Object {
      if (!mounted) return;
      AppNotifications.warning(context.l10n.activityArchiveOrderSaveFailed);
    }
  }

  Future<void> _resetManualOrder(String date) async {
    try {
      await _orderPreferences.clearOrder(date);
    } on Object {
      if (!mounted) return;
      AppNotifications.warning(context.l10n.activityArchiveOrderResetFailed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _loadedOrderDate = date;
      _manualOrder = const [];
    });
    AppNotifications.info(context.l10n.activityArchiveOrderResetSuccess);
  }

  Widget _buildActivityCard(GunlukFaaliyetTableData act) {
    return ActivityCard(
      key: ValueKey<int>(act.id),
      activity: act,
      selectedSquadId: _selectedSquadFilter,
      selectionMode: _selectionMode,
      isSelected: _selectedActivityIds.contains(act.id),
      onLongPress: _reorderMode ? null : () => _startSelection(act.id),
      onSelectionToggle: _reorderMode ? null : () => _toggleSelection(act.id),
      onDateChanged: (newDate) {
        final parsed = DateTime.tryParse(newDate);
        if (parsed != null) _changeSelectedDate(parsed);
      },
    );
  }

  Future<void> _pickArchiveDate() async {
    final picked = await pickArchiveFilterDate(context, _selectedDateFilter);
    if (!mounted || picked == null) return;
    _changeSelectedDate(picked);
  }

  void _enterExportSelection() => setState(() {
        _reorderMode = false;
        _selectionMode = true;
        _selectedActivityIds.clear();
      });

  void _openDailyBatch(
    String dateFilterStr,
    List<GunlukFaaliyetTableData> ordered,
  ) {
    openDailyBatchOutputScreen(
      context: context,
      date: dateFilterStr,
      selectedSquadId: _selectedSquadFilter,
      onApplyGroup: (groupName, currentIds, previousIds) {
        if (ordered.isEmpty) return;
        final visibleIds = ordered.map((a) => a.id).toSet();
        final matched = currentIds.where(visibleIds.contains).toSet();
        setState(() {
          _reorderMode = false;
          _selectionMode = matched.isNotEmpty;
          _selectedActivityIds
            ..clear()
            ..addAll(matched);
        });
        AppNotifications.success(
          context.l10n.dailyBatchGroupAppliedMessage(groupName),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(userSessionProvider);
    final isAdmin = session?.isAdmin ?? false;
    final activitiesAsync = ref.watch(filteredActivitiesProvider);
    ref.watch(allSquadsProvider);
    final allPersonnel = ref.watch(historicalPersonnelProvider).value ?? [];
    final personnelList = session == null ? <PersonelTableData>[] : allPersonnel;

    final dateFilterStr = DateFormat('yyyy-MM-dd').format(_selectedDateFilter);
    final now = DateTime.now();
    final isSelectedToday = _selectedDateFilter.year == now.year &&
        _selectedDateFilter.month == now.month &&
        _selectedDateFilter.day == now.day;
    final dayIds = (activitiesAsync.value ?? [])
        .where((act) => act.tarih == dateFilterStr)
        .map((act) => act.id)
        .toSet();
    final allSelected =
        dayIds.isNotEmpty && dayIds.every(_selectedActivityIds.contains);

    final scaffold = Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: ArchiveAppBar(
        isAdmin: isAdmin,
        selectionMode: _selectionMode,
        reorderMode: _reorderMode,
        selectedCount: _selectedActivityIds.length,
        dayActivityIds: dayIds,
        allSelected: allSelected,
        hasManualOrder: _manualOrder.isNotEmpty,
        isSelectedToday: isSelectedToday,
        selectedDate: _selectedDateFilter,
        onClearSelection: _clearSelection,
        onResetManualOrder: () => _resetManualOrder(dateFilterStr),
        onCloseReorder: () => setState(() => _reorderMode = false),
        onToggleSelectAll: () => setState(() {
          if (allSelected) {
            _selectedActivityIds.clear();
          } else {
            _selectedActivityIds
              ..clear()
              ..addAll(dayIds);
          }
        }),
        onExportSelected: () => _showSelectedExportOptions(
          activitiesAsync.value ?? [],
          personnelList,
        ),
        onStartSelection: () => setState(() {
          _selectionMode = true;
          _reorderMode = false;
        }),
        onPrepareOutput: () => AppNavigator.toRosterOutput(
          context,
          initialDate: dateFilterStr,
          selectedSquadId: _selectedSquadFilter,
        ),
        onExportDay: _enterExportSelection,
        onReturnToday: () => _changeSelectedDate(DateTime.now()),
        onToggleReorder: () => setState(() {
          _reorderMode = !_reorderMode;
          _selectionMode = false;
          _selectedActivityIds.clear();
        }),
        onShowConflictAudit: _showConflictAudit,
        onPickDate: _pickArchiveDate,
        onDateSelected: _changeSelectedDate,
      ),
      bottomNavigationBar: _selectionMode && !_reorderMode
          ? ArchiveSelectionBar(
              selectedCount: _selectedActivityIds.length,
              onExportToTemgundrap: () {
                final selected = (activitiesAsync.value ?? [])
                    .where((act) => _selectedActivityIds.contains(act.id))
                    .toList();
                _exportToTemgundrap(selected, personnelList);
              },
              onExportSelected: () => _showSelectedExportOptions(
                activitiesAsync.value ?? [],
                personnelList,
              ),
            )
          : null,
      body: TurkishFlagWatermarkBackground(
        child: ResponsiveCenter(
          maxWidth: AppSpacing.readableContentWidth,
          padding: EdgeInsets.zero,
          child: activitiesAsync.when(
            data: (activities) {
              final filtered = activities
                  .where((act) => act.tarih == dateFilterStr)
                  .toList()
                ..sort((a, b) {
                  final dateOrder = b.tarih.compareTo(a.tarih);
                  return dateOrder != 0 ? dateOrder : b.id.compareTo(a.id);
                });
              _pruneSelectionAfterBuild(filtered.map((a) => a.id));
              final ordered = _applyManualOrder(filtered, dateFilterStr);

              return ArchiveActivityList(
                ordered: ordered,
                selectedDate: _selectedDateFilter,
                isSelectedToday: isSelectedToday,
                selectionMode: _selectionMode,
                reorderMode: _reorderMode,
                cardBuilder: _buildActivityCard,
                onReturnToday: () => _changeSelectedDate(DateTime.now()),
                onOpenDailyBatchEmpty: () =>
                    _openDailyBatch(dateFilterStr, const []),
                onOpenDailyBatchWithList: () =>
                    _openDailyBatch(dateFilterStr, ordered),
                onSelectMode: () => setState(() {
                  _selectionMode = true;
                  _reorderMode = false;
                }),
                onCombine: () => AppNavigator.toRosterOutput(
                  context,
                  initialDate: dateFilterStr,
                  selectedSquadId: _selectedSquadFilter,
                ),
                onReorderMode: () => setState(() {
                  _reorderMode = true;
                  _selectionMode = false;
                  _selectedActivityIds.clear();
                }),
                onReorderItem: (oldIndex, newIndex) =>
                    _handleReorder(ordered, dateFilterStr, oldIndex, newIndex),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Text(context.l10n.commonErrorWithDetails(err.toString())),
            ),
          ),
        ),
      ),
    );
    return PopScope(
      canPop: !_selectionMode && !_reorderMode,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_selectionMode) {
          _clearSelection();
        } else if (_reorderMode) {
          setState(() => _reorderMode = false);
        }
      },
      child: scaffold,
    );
  }
}
