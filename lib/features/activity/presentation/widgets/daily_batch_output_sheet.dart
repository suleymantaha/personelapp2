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
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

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

  List<DailyOutputGroup> _groups = const [];
  List<DailyBatchGroupPlan> _plans = const [];
  List<RosterSigner> _signers = List.of(heybetRosterSigners);
  MonthlyBatchExportFormat _format = MonthlyBatchExportFormat.excelMultiSheet;
  bool _applyXRule = false;
  bool _rankOrdered = false;
  bool _loading = true;
  bool _exporting = false;
  String? _error;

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
          .buildGroupPlans(
        date: widget.date,
        groups: groups,
        carryoverRules: carryover,
        authorizedTeamId: team,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _signers = signers;
        _plans = plans;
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

  Future<void> _manageGroups() async {
    final updated = await showDialog<List<DailyOutputGroup>>(
      context: context,
      builder: (_) => DailyOutputGroupsManagerDialog(initialGroups: _groups),
    );
    if (!mounted || updated == null) return;
    await _groupPrefs.saveGroups(updated);
    await _load();
  }

  Future<void> _editPlanCards(int index) async {
    final plan = _plans[index];
    final asDayPlan = MonthlyBatchDayPlan(
      date: plan.date,
      currentCards: plan.currentCards,
      previousCards: plan.previousCards,
      selectedCurrentIds: plan.selectedCurrentIds,
      selectedPreviousIds: plan.selectedPreviousIds,
      cardPeople: plan.cardPeople,
      isCustomized: plan.isCustomized,
    );
    final updated = await showModalBottomSheet<MonthlyBatchDayPlan>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MonthlyBatchDayEditSheet(plan: asDayPlan),
    );
    if (!mounted || updated == null) return;
    setState(() {
      final next = List<DailyBatchGroupPlan>.of(_plans);
      next[index] = plan.copyWith(
        selectedCurrentIds: updated.selectedCurrentIds,
        selectedPreviousIds: updated.selectedPreviousIds,
        isCustomized: true,
      );
      _plans = next;
    });
  }

  Future<Map<int, Map<int, MatrixDayCell>>?> _loadMatrixIfNeeded() async {
    if (!_applyXRule) return null;
    final ids = <int>{
      for (final p in _plans)
        if (p.group.enabled) ...p.uniqueSelectedPeople,
    };
    if (ids.isEmpty) return const {};
    return ref
        .read(matrixRepositoryProvider)
        .watchMonthlyMatrix(widget.date.substring(0, 7), personnelIds: ids)
        .first;
  }

  Future<void> _runExport({required bool share}) async {
    if (_exporting || _loading) return;
    final l10n = context.l10n;
    final activePlans =
        _plans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (activePlans.isEmpty) {
      AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
      return;
    }

    setState(() => _exporting = true);
    try {
      final team = await _authorizedTeam();
      final matrix = await _loadMatrixIfNeeded();
      final service = DailyBatchRosterService(ref.read(databaseProvider));

      if (_format == MonthlyBatchExportFormat.excelMultiSheet) {
        final workbook = await service.generateMultiSheetExcel(
          date: widget.date,
          plans: _plans,
          signers: _signers,
          matrixData: matrix,
          applyXRule: _applyXRule,
          rankOrdered: _rankOrdered,
          authorizedTeamId: team,
          selectedSquadId: widget.selectedSquadId,
        );
        if (!mounted) return;
        if (workbook == null) {
          AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
          return;
        }
        if (share) {
          await MonthlyBatchFileWriter.shareSingleFile(
            fileName: workbook.fileName,
            bytes: workbook.bytes,
            shareText: l10n.dailyBatchMultiSheetShareText(
              widget.date,
              activePlans.length,
            ),
          );
        } else {
          final path = await MonthlyBatchFileWriter.saveSingleFileToDevice(
            fileName: workbook.fileName,
            bytes: workbook.bytes,
          );
          if (mounted && path != null) {
            AppNotifications.success(l10n.monthlyBatchSingleFileSavedSuccess(path));
          }
        }
        return;
      }

      final result = await service.generateSeparateFiles(
        date: widget.date,
        plans: _plans,
        format: _format,
        signers: _signers,
        matrixData: matrix,
        applyXRule: _applyXRule,
        rankOrdered: _rankOrdered,
        authorizedTeamId: team,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted) return;
      if (result.files.isEmpty) {
        AppNotifications.warning(l10n.dailyBatchNoExportableGroups);
        return;
      }
      if (share) {
        await MonthlyBatchFileWriter.shareMultipleFiles(
          files: result.files,
          shareText: l10n.dailyBatchMultiSheetShareText(
            widget.date,
            result.files.length,
          ),
        );
      } else {
        final dirPath = await MonthlyBatchFileWriter.saveIndividualFilesToFolder(
          yearMonth: widget.date,
          folderName: 'Gunluk_Cikti_${widget.date}',
          files: result.files,
          pickerConfirmLabel: l10n.monthlyBatchPickFolderButton,
        );
        if (mounted && dirPath != null) {
          AppNotifications.success(
            l10n.dailyBatchFolderSavedSuccess(result.files.length, dirPath),
          );
        }
      }
    } catch (e) {
      if (mounted) AppNotifications.error('$e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateLabel = DateFormat('d MMMM yyyy', 'tr')
        .format(DateFormat('yyyy-MM-dd').parseStrict(widget.date));
    final activeCount =
        _plans.where((p) => p.group.enabled && p.hasSelection).length;
    final isMultiSheet = _format == MonthlyBatchExportFormat.excelMultiSheet;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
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
                        '${l10n.dailyBatchTitle} · $dateLabel',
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
            const SizedBox(height: 12),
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
            const SizedBox(height: 8),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.monthlyBatchApplyXRuleLabel),
              value: _applyXRule,
              onChanged:
                  _exporting ? null : (v) => setState(() => _applyXRule = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.monthlyBatchRankOrderLabel),
              value: _rankOrdered,
              onChanged:
                  _exporting ? null : (v) => setState(() => _rankOrdered = v),
            ),
            const Divider(height: 16),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!))
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: _plans.length,
                          itemBuilder: (_, i) {
                            final plan = _plans[i];
                            final cardNames = plan.selectedSources
                                .map((c) => c.faaliyetAdi)
                                .join(', ');
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Checkbox(
                                  value: plan.group.enabled,
                                  onChanged: _exporting
                                      ? null
                                      : (v) {
                                          final next =
                                              List<DailyBatchGroupPlan>.of(
                                                  _plans);
                                          next[i] = plan.copyWith(
                                            group: plan.group.copyWith(
                                              enabled: v ?? true,
                                            ),
                                          );
                                          setState(() => _plans = next);
                                        },
                                ),
                                title: Text(
                                  plan.group.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan.hasSelection
                                          ? l10n.dailyBatchGroupStats(
                                              plan.selectedCurrentIds.length,
                                              plan.selectedPreviousIds.length,
                                              plan.uniqueSelectedPeople.length,
                                            )
                                          : l10n.dailyBatchGroupEmpty,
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
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: l10n.dailyBatchEditCardsTooltip,
                                      onPressed: _exporting
                                          ? null
                                          : () => _editPlanCards(i),
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 20),
                                    ),
                                    IconButton(
                                      tooltip:
                                          l10n.dailyBatchApplyToSelectionTooltip,
                                      onPressed: _exporting || !plan.hasSelection
                                          ? null
                                          : () {
                                              widget.onApplyGroup(
                                                plan.group.name,
                                                List.of(
                                                    plan.selectedCurrentIds),
                                                List.of(
                                                    plan.selectedPreviousIds),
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
                      icon: Icon(isMultiSheet
                          ? Icons.download_outlined
                          : Icons.folder_outlined),
                      label: Text(isMultiSheet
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
                    label: Text(isMultiSheet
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
