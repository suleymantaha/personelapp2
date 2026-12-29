import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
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

  int _loadGeneration = 0;

  Future<void> _loadMonth() async {
    final generation = ++_loadGeneration;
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
      if (!mounted || generation != _loadGeneration) return;
      setState(() { _rules = rules; _plans = plans; _loading = false; });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() { _error = '$e'; _loading = false; });
    }
  }

  void _shiftMonth(int delta) {
    if (_exporting) return;
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _loadMonth();
  }

  Future<void> _openCarryoverRules() async {
    if (_exporting) return;
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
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
      useSafeArea: true,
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
      if (!mounted) return;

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
    final cs = Theme.of(context).colorScheme;
    final readyDays = _plans.where((p) => p.hasSelection).length;
    final totalPeople = _plans.fold<int>(
      0,
      (sum, plan) => sum + plan.uniqueSelectedPeople.length,
    );
    final monthLabel = DateFormat('MMMM yyyy', 'tr').format(_month);
    final formattedPeople = NumberFormat.decimalPattern('tr').format(
      totalPeople,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.monthlyBatchOutputTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: l10n.monthlyBatchCarryoverRulesTooltip,
              child: OutlinedButton.icon(
                key: const Key('monthly-batch-rules-btn'),
                onPressed: _exporting ? null : _openCarryoverRules,
                icon: const Icon(Icons.tune_outlined, size: 17),
                label: Text(l10n.monthlyBatchRulesAction),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
              ),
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MonthNavigatorBar(
                        monthLabel: monthLabel,
                        readySummary: l10n.monthlyBatchSummaryDays(
                          readyDays,
                          _plans.length,
                        ),
                        hasReadyDays: readyDays > 0,
                        enabled: !_exporting,
                        onPrev: () => _shiftMonth(-1),
                        onNext: () => _shiftMonth(1),
                      ),
                      const SizedBox(height: 12),
                      MonthlyBatchControlsCard(
                        readyDays: readyDays,
                        totalDays: _plans.length,
                        format: _format,
                        applyXRule: _applyXRule,
                        rankOrdered: _rankOrdered,
                        exporting: _exporting,
                        progressText: _progressText,
                        onFormatChanged: (f) => setState(() => _format = f),
                        onApplyXRuleChanged: (v) =>
                            setState(() => _applyXRule = v),
                        onRankOrderChanged: (v) =>
                            setState(() => _rankOrdered = v),
                      ),
                      if (!_loading && _error == null && _plans.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.monthlyBatchDailyPlanHeader(_plans.length),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                    ),
                              ),
                            ),
                            if (totalPeople > 0)
                              ArchiveMetricPill(
                                label: l10n.monthlyBatchTotalPeoplePill(
                                  formattedPeople,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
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
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverList.separated(
                    itemCount: _plans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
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
      bottomNavigationBar: NizamStickyActionBar(
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _exporting || _loading || readyDays == 0
                      ? null
                      : () => _runExport(asZip: false),
                  icon: Icon(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? Icons.save_alt_outlined
                        : Icons.folder_outlined,
                    size: 19,
                  ),
                  label: Text(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? l10n.monthlyBatchSaveSingleExcelAction
                        : l10n.monthlyBatchSaveFolderAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _exporting || _loading || readyDays == 0
                      ? null
                      : () => _runExport(asZip: true),
                  icon: Icon(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? Icons.share_outlined
                        : Icons.folder_zip_outlined,
                    size: 19,
                  ),
                  label: Text(
                    _format == MonthlyBatchExportFormat.excelMultiSheet
                        ? l10n.monthlyBatchShareSingleExcelAction
                        : l10n.monthlyBatchShareZipAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthNavigatorBar extends StatelessWidget {
  const _MonthNavigatorBar({
    required this.monthLabel,
    required this.readySummary,
    required this.hasReadyDays,
    required this.enabled,
    required this.onPrev,
    required this.onNext,
  });

  final String monthLabel;
  final String readySummary;
  final bool hasReadyDays;
  final bool enabled;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        _NavChevronButton(
          tooltip: l10n.monthlyBatchPrevMonthTooltip,
          icon: Icons.chevron_left_rounded,
          onPressed: enabled ? onPrev : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 16,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        monthLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: hasReadyDays
                            ? (Theme.of(context).brightness == Brightness.dark
                                ? AppColors.approvedDark
                                : AppColors.approvedGreen)
                            : cs.onSurfaceVariant.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      readySummary,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _NavChevronButton(
          tooltip: l10n.monthlyBatchNextMonthTooltip,
          icon: Icons.chevron_right_rounded,
          onPressed: enabled ? onNext : null,
        ),
      ],
    );
  }
}

class _NavChevronButton extends StatelessWidget {
  const _NavChevronButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              color: onPressed != null
                  ? cs.onSurface
                  : cs.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}
