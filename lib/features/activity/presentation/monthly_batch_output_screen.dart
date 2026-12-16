import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/widgets/carryover_rules_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/monthly_batch_controls_card.dart';
import 'package:personelapp2/features/activity/presentation/widgets/monthly_batch_day_edit_sheet.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_file_writer.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/roster_signature_store.dart';

class MonthlyBatchOutputScreen extends ConsumerStatefulWidget {
  const MonthlyBatchOutputScreen({
    super.key,
    this.initialYearMonth,
    this.selectedSquadId,
  });

  final String? initialYearMonth;
  final int? selectedSquadId;

  @override
  ConsumerState<MonthlyBatchOutputScreen> createState() =>
      _MonthlyBatchOutputScreenState();
}

class _MonthlyBatchOutputScreenState
    extends ConsumerState<MonthlyBatchOutputScreen> {
  final _carryoverPrefs = const CarryoverDutyPreferences();
  final _signatureStore = RosterSignatureStore();

  late DateTime _month = _parseInitialMonth(widget.initialYearMonth);
  Set<String> _rules = Set<String>.from(CarryoverDutyPreferences.defaultRules);
  List<MonthlyBatchDayPlan> _plans = [];
  MonthlyBatchExportFormat _format = MonthlyBatchExportFormat.excelMultiSheet;
  bool _applyXRule = true;
  bool _rankOrdered = false;
  bool _loading = true;
  bool _exporting = false;
  String? _progressText;
  String? _error;

  static DateTime _parseInitialMonth(String? raw) {
    if (raw != null && RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(raw)) {
      final parsed = DateTime.tryParse('$raw-01');
      if (parsed != null) return DateTime(parsed.year, parsed.month);
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  String get _yearMonth => DateFormat('yyyy-MM').format(_month);

  @override
  void initState() {
    super.initState();
    _loadMonth();
  }

  Future<void> _loadMonth() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = ref.read(userSessionProvider);
      if (session == null) {
        throw StateError(context.l10n.authSessionUnverified);
      }
      final teamId = await ref
          .read(activityRepositoryProvider)
          .requireOutputAuthority(session);
      final rules = await _carryoverPrefs.loadRules();
      final plans = await MonthlyBatchRosterService(ref.read(databaseProvider))
          .buildMonthPlan(
        year: _month.year,
        month: _month.month,
        carryoverRules: rules,
        authorizedTeamId: teamId,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted) return;
      setState(() {
        _rules = rules;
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

  void _shiftMonth(int delta) {
    if (_exporting) return;
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _loadMonth();
  }

  Future<void> _openCarryoverRules() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => CarryoverRulesDialog(
        initialRules: _rules,
        onSave: _carryoverPrefs.saveRules,
      ),
    );
    if (changed == true && mounted) await _loadMonth();
  }

  Future<void> _editDay(int index) async {
    if (_exporting) return;
    final updated = await showModalBottomSheet<MonthlyBatchDayPlan>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => MonthlyBatchDayEditSheet(plan: _plans[index]),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _plans = List<MonthlyBatchDayPlan>.of(_plans)..[index] = updated;
    });
  }

  Future<void> _runExport({required bool asZip}) async {
    if (_exporting || _loading) return;
    final l10n = context.l10n;
    setState(() {
      _exporting = true;
      _error = null;
      _progressText = null;
    });
    try {
      final session = ref.read(userSessionProvider);
      if (session == null) throw StateError(l10n.authSessionUnverified);
      final teamId = await ref
          .read(activityRepositoryProvider)
          .requireOutputAuthority(session);
      final signers = await _signatureStore.load();
      final matrixData = _applyXRule
          ? await ref
              .read(matrixRepositoryProvider)
              .watchMonthlyMatrix(_yearMonth, timId: widget.selectedSquadId)
              .first
          : null;

      final exporter = MonthlyBatchRosterExporter(ref.read(databaseProvider));
      if (_format == MonthlyBatchExportFormat.excelMultiSheet) {
        final singleFile = await exporter.generateMultiSheetExcel(
          yearMonth: _yearMonth,
          plans: _plans,
          documentTitle: l10n.rosterOutputSelectedCardsTitle,
          signers: signers,
          matrixData: matrixData,
          applyXRule: _applyXRule,
          rankOrdered: _rankOrdered,
          authorizedTeamId: teamId,
          selectedSquadId: widget.selectedSquadId,
          onProgress: (done, total, date) {
            if (!mounted || date.isEmpty) return;
            setState(() {
              _progressText =
                  l10n.monthlyBatchProgressText(done + 1, total, date);
            });
          },
        );
        if (!mounted) return;
        if (singleFile == null) {
          AppNotifications.warning(l10n.monthlyBatchNoExportableDays);
          return;
        }
        if (asZip) {
          await MonthlyBatchFileWriter.shareSingleFile(
            fileName: singleFile.fileName,
            bytes: singleFile.bytes,
            shareText: l10n.monthlyBatchZipShareText(
              _yearMonth,
              _plans.where((p) => p.hasSelection).length,
            ),
          );
        } else {
          final savedPath = await MonthlyBatchFileWriter.saveSingleFileToDevice(
            fileName: singleFile.fileName,
            bytes: singleFile.bytes,
          );
          if (savedPath != null && mounted) {
            AppNotifications.success(
              l10n.monthlyBatchSingleFileSavedSuccess(savedPath),
            );
          }
        }
        return;
      }

      final result = await exporter.generateFiles(
        plans: _plans,
        format: _format,
        documentTitle: l10n.rosterOutputSelectedCardsTitle,
        signers: signers,
        matrixData: matrixData,
        applyXRule: _applyXRule,
        rankOrdered: _rankOrdered,
        authorizedTeamId: teamId,
        selectedSquadId: widget.selectedSquadId,
        onProgress: (done, total, date) {
          if (!mounted || date.isEmpty) return;
          setState(() {
            _progressText = l10n.monthlyBatchProgressText(done + 1, total, date);
          });
        },
      );

      if (!mounted) return;
      if (result.files.isEmpty) {
        AppNotifications.warning(l10n.monthlyBatchNoExportableDays);
        return;
      }

      if (asZip) {
        await MonthlyBatchFileWriter.shareAsZip(
          yearMonth: _yearMonth,
          files: result.files,
          shareText:
              l10n.monthlyBatchZipShareText(_yearMonth, result.files.length),
        );
      } else {
        final savedPath = await MonthlyBatchFileWriter.saveIndividualFilesToFolder(
          yearMonth: _yearMonth,
          files: result.files,
          pickerConfirmLabel: l10n.monthlyBatchPickFolderButton,
        );
        if (savedPath != null && mounted) {
          AppNotifications.success(
            l10n.monthlyBatchFolderSavedSuccess(result.files.length, savedPath),
          );
        }
      }
    } catch (e) {
      if (mounted) AppNotifications.error('$e');
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
          _progressText = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final readyDays = _plans.where((p) => p.hasSelection).length;
    final monthLabel = DateFormat('MMMM yyyy', 'tr').format(_month);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.monthlyBatchOutputTitle),
        actions: [
          IconButton(
            tooltip: l10n.monthlyBatchCarryoverRulesTooltip,
            onPressed: _exporting ? null : _openCarryoverRules,
            icon: const Icon(Icons.tune_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.monthlyBatchPrevMonthTooltip,
                      onPressed: _exporting ? null : () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        monthLabel,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.monthlyBatchNextMonthTooltip,
                      onPressed: _exporting ? null : () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MonthlyBatchControlsCard(
                  readyDays: readyDays,
                  totalDays: _plans.length,
                  format: _format,
                  applyXRule: _applyXRule,
                  rankOrdered: _rankOrdered,
                  exporting: _exporting,
                  progressText: _progressText,
                  onFormatChanged: (f) => setState(() => _format = f),
                  onApplyXRuleChanged: (v) => setState(() => _applyXRule = v),
                  onRankOrderChanged: (v) => setState(() => _rankOrdered = v),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(child: Text(_error!))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: _plans.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 6),
                            itemBuilder: (_, index) => MonthlyBatchDayTile(
                              plan: _plans[index],
                              onTap: () => _editDay(index),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _exporting || _loading || readyDays == 0
                      ? null
                      : () => _runExport(asZip: false),
                  icon: Icon(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? Icons.save_alt_outlined
                        : Icons.folder_outlined,
                  ),
                  label: Text(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? l10n.monthlyBatchSaveSingleExcelAction
                        : l10n.monthlyBatchSaveFolderAction,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _exporting || _loading || readyDays == 0
                      ? null
                      : () => _runExport(asZip: true),
                  icon: Icon(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? Icons.share_outlined
                        : Icons.folder_zip_outlined,
                  ),
                  label: Text(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? l10n.monthlyBatchShareSingleExcelAction
                        : l10n.monthlyBatchShareZipAction,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
