import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_output_group_editor_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/monthly_batch_day_edit_sheet.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_file_writer.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:personelapp2/features/activity/services/roster_signature_store.dart';

typedef DailyGroupApplyCallback = void Function(
  String groupName,
  List<int> currentIds,
  List<int> previousIds,
);

Future<void> showDailyBatchOutputSheet({
  required BuildContext context,
  required String date,
  int? selectedSquadId,
  required DailyGroupApplyCallback onApplyGroup,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DailyBatchOutputSheet(
        date: date,
        selectedSquadId: selectedSquadId,
        onApplyGroup: onApplyGroup,
      ),
    );

class DailyBatchOutputSheet extends ConsumerStatefulWidget {
  const DailyBatchOutputSheet({
    super.key,
    required this.date,
    this.selectedSquadId,
    required this.onApplyGroup,
  });

  final String date;
  final int? selectedSquadId;
  final DailyGroupApplyCallback onApplyGroup;

  @override
  ConsumerState<DailyBatchOutputSheet> createState() =>
      _DailyBatchOutputSheetState();
}

class _DailyBatchOutputSheetState extends ConsumerState<DailyBatchOutputSheet> {
  final _groupPrefs = const DailyOutputGroupPreferences();
  final _carryoverPrefs = const CarryoverDutyPreferences();
  final _signatureStore = RosterSignatureStore();

  late String _startDate = widget.date;
  late String _endDate = widget.date;
  List<DailyOutputGroup> _groups = const [];
  List<ArchiveRangeGroupPlan> _rangePlans = const [];
  List<RosterSigner> _signers = List.of(heybetRosterSigners);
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await _groupPrefs.loadGroups();
      final carryover = await _carryoverPrefs.loadRules();
      final signers = await _signatureStore.load();
      final team = await _authorizedTeam();
      final plans = await DailyBatchRosterService(ref.read(databaseProvider))
          .buildRangeGroupPlans(
        startDate: _startDate,
        endDate: _endDate,
        groups: groups,
        carryoverRules: carryover,
        authorizedTeamId: team,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _signers = signers;
        _rangePlans = plans;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _pickRange() async {
    final fmt = DateFormat('yyyy-MM-dd');
    final initial = DateTimeRange(
      start: fmt.parseStrict(_startDate),
      end: fmt.parseStrict(_endDate),
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: initial,
    );
    if (!mounted || picked == null) return;
    _setRange(fmt.format(picked.start), fmt.format(picked.end));
  }

  void _setRange(String start, String end) {
    if (start == _startDate && end == _endDate) return;
    setState(() {
      _startDate = start;
      _endDate = end;
    });
    _load();
  }

  void _selectThisWeek() {
    final fmt = DateFormat('yyyy-MM-dd');
    final base = fmt.parseStrict(widget.date);
    final monday = base.subtract(Duration(days: base.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    _setRange(fmt.format(monday), fmt.format(sunday));
  }

  void _selectThisMonth() {
    final fmt = DateFormat('yyyy-MM-dd');
    final base = fmt.parseStrict(widget.date);
    final first = DateTime(base.year, base.month, 1);
    final last = DateTime(base.year, base.month + 1, 0);
    _setRange(fmt.format(first), fmt.format(last));
  }

  Future<void> _manageGroups() async {
    final updated = await showDialog<List<DailyOutputGroup>>(
      context: context,
      builder: (_) => DailyOutputGroupsManagerDialog(initialGroups: _groups),
    );
    if (!mounted || updated == null) return;
    await _groupPrefs.saveGroups(updated);
    await _load();
  }

  Future<void> _editSingleDayCards(int index) async {
    final groupPlan = _rangePlans[index];
    if (!groupPlan.isSingleDay || groupPlan.dayPlans.isEmpty) return;
    final dayPlan = groupPlan.dayPlans.single;
    final asDayPlan = MonthlyBatchDayPlan(
      date: dayPlan.date,
      currentCards: dayPlan.currentCards,
      previousCards: dayPlan.previousCards,
      selectedCurrentIds: dayPlan.selectedCurrentIds,
      selectedPreviousIds: dayPlan.selectedPreviousIds,
      cardPeople: dayPlan.cardPeople,
      isCustomized: dayPlan.isCustomized,
    );
    final updated = await showModalBottomSheet<MonthlyBatchDayPlan>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MonthlyBatchDayEditSheet(plan: asDayPlan),
    );
    if (!mounted || updated == null) return;
    setState(() {
      final next = List<ArchiveRangeGroupPlan>.of(_rangePlans);
      next[index] = groupPlan.copyWith(
        dayPlans: [
          dayPlan.copyWith(
            selectedCurrentIds: updated.selectedCurrentIds,
            selectedPreviousIds: updated.selectedPreviousIds,
            isCustomized: true,
          ),
        ],
      );
      _rangePlans = next;
    });
  }

  Future<void> _deliverFiles(
    List<MonthlyBatchGeneratedFile> files, {
    required bool share,
  }) async {
    final l10n = context.l10n;
    final rangeTag = _isSingleDay ? _startDate : '${_startDate}_$_endDate';
    final rangeDisplay = _isSingleDay ? _startDate : '$_startDate - $_endDate';
    if (files.isEmpty) {
      AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
      return;
    }

    if (share) {
      if (files.length == 1) {
        await MonthlyBatchFileWriter.shareSingleFile(
          fileName: files.single.fileName,
          bytes: files.single.bytes,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, 1),
        );
      } else if (files.length <= 8) {
        await MonthlyBatchFileWriter.shareMultipleFiles(
          files: files,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, files.length),
        );
      } else {
        await MonthlyBatchFileWriter.shareAsZip(
          yearMonth: rangeTag,
          files: files,
          shareText: l10n.dailyBatchRangeShareText(rangeDisplay, files.length),
        );
      }
      return;
    }

    if (files.length == 1) {
      final path = await MonthlyBatchFileWriter.saveSingleFileToDevice(
        fileName: files.single.fileName,
        bytes: files.single.bytes,
      );
      if (mounted && path != null) {
        AppNotifications.success(l10n.monthlyBatchSingleFileSavedSuccess(path));
      }
    } else {
      final dirPath = await MonthlyBatchFileWriter.saveIndividualFilesToFolder(
        yearMonth: rangeTag,
        folderName: 'Faaliyet_Ciktilari_$rangeTag',
        files: files,
        pickerConfirmLabel: l10n.monthlyBatchPickFolderButton,
      );
      if (mounted && dirPath != null) {
        AppNotifications.success(
          l10n.dailyBatchFilesSavedSuccess(files.length, dirPath),
        );
      }
    }
  }

  Future<void> _runExport({required bool share}) async {
    if (_exporting || _loading) return;
    final l10n = context.l10n;
    final activeGroups =
        _rangePlans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (activeGroups.isEmpty) {
      AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
      return;
    }

    setState(() => _exporting = true);
    try {
      final team = await _authorizedTeam();
      final service = DailyBatchRosterService(ref.read(databaseProvider));

      final List<MonthlyBatchGeneratedFile> files;
      if (_format == MonthlyBatchExportFormat.excelMultiSheet) {
        files = await service.generateRangeMultiSheetWorkbooks(
          rangePlans: _rangePlans,
          signers: _signers,
          rankOrdered: _rankOrdered,
          authorizedTeamId: team,
          selectedSquadId: widget.selectedSquadId,
        );
      } else {
        final result = await service.generateRangeSeparateFiles(
          rangePlans: _rangePlans,
          format: _format,
          signers: _signers,
          rankOrdered: _rankOrdered,
          authorizedTeamId: team,
          selectedSquadId: widget.selectedSquadId,
        );
        files = result.files;
      }
      if (!mounted) return;
      await _deliverFiles(files, share: share);
    } catch (e) {
      if (mounted) AppNotifications.error('$e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _rangeLabel() {
    final fmt = DateFormat('yyyy-MM-dd');
    final start = fmt.parseStrict(_startDate);
    final end = fmt.parseStrict(_endDate);
    if (_isSingleDay) return DateFormat('d MMMM yyyy', 'tr').format(start);
    return '${DateFormat('d MMM', 'tr').format(start)} - '
        '${DateFormat('d MMM yyyy', 'tr').format(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeCount =
        _rangePlans.where((p) => p.group.enabled && p.hasSelection).length;
    final isSingleWorkbook =
        _format == MonthlyBatchExportFormat.excelMultiSheet && _isSingleDay;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dailyBatchTitle,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l10n.dailyBatchSubtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('daily-batch-manage-groups'),
                  tooltip: l10n.dailyBatchManageGroups,
                  onPressed: _exporting ? null : _manageGroups,
                  icon: const Icon(Icons.tune_outlined),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('daily-batch-range-picker'),
                    onPressed: _exporting ? null : _pickRange,
                    icon: const Icon(Icons.date_range_outlined, size: 18),
                    label: Text(_rangeLabel()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.dailyBatchQuickSelectedDay),
                  selected: _startDate == widget.date && _endDate == widget.date,
                  onSelected: _exporting
                      ? null
                      : (_) => _setRange(widget.date, widget.date),
                ),
                ActionChip(
                  label: Text(l10n.dailyBatchQuickThisWeek),
                  onPressed: _exporting ? null : _selectThisWeek,
                ),
                ActionChip(
                  label: Text(l10n.dailyBatchQuickThisMonth),
                  onPressed: _exporting ? null : _selectThisMonth,
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<MonthlyBatchExportFormat>(
              segments: [
                ButtonSegment(
                  value: MonthlyBatchExportFormat.excelMultiSheet,
                  icon: const Icon(Icons.library_books_outlined, size: 16),
                  label: Text(l10n.dailyBatchFormatMultiSheet),
                ),
                ButtonSegment(
                  value: MonthlyBatchExportFormat.pdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                  label: Text(l10n.dailyBatchFormatPdf),
                ),
                ButtonSegment(
                  value: MonthlyBatchExportFormat.excel,
                  icon: const Icon(Icons.table_view_outlined, size: 16),
                  label: Text(l10n.dailyBatchFormatExcel),
                ),
              ],
              selected: {_format},
              onSelectionChanged: _exporting
                  ? null
                  : (s) => setState(() => _format = s.first),
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.monthlyBatchRankOrderLabel),
              value: _rankOrdered,
              onChanged:
                  _exporting ? null : (v) => setState(() => _rankOrdered = v),
            ),
            const Divider(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!))
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: _rangePlans.length,
                          itemBuilder: (_, i) {
                            final groupPlan = _rangePlans[i];
                            final singlePlan = groupPlan.isSingleDay &&
                                    groupPlan.dayPlans.isNotEmpty
                                ? groupPlan.dayPlans.single
                                : null;
                            final cardNames = singlePlan == null
                                ? ''
                                : singlePlan.selectedSources
                                    .map((c) => c.faaliyetAdi)
                                    .join(', ');
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Checkbox(
                                  value: groupPlan.group.enabled,
                                  onChanged: _exporting
                                      ? null
                                      : (v) {
                                          final next =
                                              List<ArchiveRangeGroupPlan>.of(
                                                  _rangePlans);
                                          next[i] = groupPlan.copyWith(
                                            group: groupPlan.group.copyWith(
                                              enabled: v ?? true,
                                            ),
                                          );
                                          setState(() => _rangePlans = next);
                                        },
                                ),
                                title: Text(
                                  groupPlan.group.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      singlePlan != null
                                          ? (singlePlan.hasSelection
                                              ? l10n.dailyBatchGroupStats(
                                                  singlePlan
                                                      .selectedCurrentIds.length,
                                                  singlePlan
                                                      .selectedPreviousIds
                                                      .length,
                                                  singlePlan
                                                      .uniqueSelectedPeople
                                                      .length,
                                                )
                                              : l10n.dailyBatchGroupEmpty)
                                          : (groupPlan.hasSelection
                                              ? l10n.dailyBatchRangeGroupStats(
                                                  groupPlan.activeDayCount,
                                                  groupPlan.totalCardCount,
                                                )
                                              : l10n.dailyBatchRangeEmpty),
                                    ),
                                    if (cardNames.isNotEmpty)
                                      Text(
                                        cardNames,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                  ],
                                ),
                                trailing: singlePlan == null
                                    ? null
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip:
                                                l10n.dailyBatchEditCardsTooltip,
                                            onPressed: _exporting
                                                ? null
                                                : () => _editSingleDayCards(i),
                                            icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 20),
                                          ),
                                          IconButton(
                                            tooltip: l10n
                                                .dailyBatchApplyToSelectionTooltip,
                                            onPressed: _exporting ||
                                                    !singlePlan.hasSelection
                                                ? null
                                                : () {
                                                    widget.onApplyGroup(
                                                      groupPlan.group.name,
                                                      List.of(singlePlan
                                                          .selectedCurrentIds),
                                                      List.of(singlePlan
                                                          .selectedPreviousIds),
                                                    );
                                                    Navigator.of(context).pop();
                                                  },
                                            icon: const Icon(
                                                Icons.checklist_rtl_outlined,
                                                size: 20),
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          },
                        ),
            ),
            const SizedBox(height: 8),
            if (_exporting) const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Row(
              children: [
                if (!kIsWeb) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('daily-batch-save'),
                      onPressed: _exporting || _loading || activeCount == 0
                          ? null
                          : () => _runExport(share: false),
                      icon: Icon(isSingleWorkbook
                          ? Icons.download_outlined
                          : Icons.folder_outlined),
                      label: Text(isSingleWorkbook
                          ? l10n.monthlyBatchSaveSingleExcelAction
                          : l10n.monthlyBatchSaveFolderAction),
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
                    icon: const Icon(Icons.share_outlined),
                    label: Text(isSingleWorkbook
                        ? l10n.monthlyBatchShareSingleExcelAction
                        : l10n.dailyBatchShareFilesAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
