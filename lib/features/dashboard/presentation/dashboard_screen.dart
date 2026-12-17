import 'dart:math' as math;
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';
import 'package:personelapp2/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_action_tone.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_actions.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_bento_module_card.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_bottom_dock.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_brand_header.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_clipboard_banner.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_day_plan_card.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_menu_card.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_primary_bento_row.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_settings.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_unassigned_sheet.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  bool? _manualTomorrowSelection;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(dashboardRefreshTickProvider.notifier).state++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(userSessionProvider);
    final isAdmin = session?.isAdmin ?? false;
    final now = ref.watch(dashboardClockProvider);
    final pendingList = ref.watch(pendingAssignmentsProvider).valueOrNull ?? const [];
    final overview = ref.watch(dashboardOverviewProvider).valueOrNull ??
        DashboardOverviewData.placeholder(now);
    final clipboardHint = ref.watch(dashboardClipboardHintProvider).valueOrNull;

    final showingTomorrow =
        _manualTomorrowSelection ?? overview.autoFocusTomorrow;
    final activePlan = showingTomorrow ? overview.tomorrow : overview.today;
    final l10n = context.l10n;
    final dark = context.isDarkMode;

    final personnelSubtitle = overview.isLoaded && overview.activePersonnelCount > 0
        ? l10n.dashboardPersonnelCountSubtitle(
            overview.activePersonnelCount,
            overview.squadCount,
          )
        : (isAdmin
            ? l10n.dashboardRegisterAndAuth
            : l10n.dashboardRosterStatus);

    final moduleCards = <Widget>[
      DashboardBentoModuleCard(
        key: const ValueKey('dashboard-module-matrix'),
        icon: Icons.grid_on_rounded,
        title: l10n.dashboardMonthlyMatrix,
        subtitle: l10n.dashboardExcelDistribution,
        accentColor: DutyColorPalette.colorFor('HEYBET', isDark: dark),
        badgeText: overview.matrixFillPercent != null
            ? l10n.dashboardFillRateBadge(overview.matrixFillPercent!)
            : null,
        onTap: () => AppNavigator.toMonthlyMatrix(context),
        quickChips: [
          BentoQuickChip(
            key: const ValueKey('dashboard-chip-matrix'),
            label: l10n.dashboardMatrixChipGrid,
            highlighted: true,
            onTap: () => AppNavigator.toMonthlyMatrix(context),
          ),
          BentoQuickChip(
            key: const ValueKey('dashboard-chip-matrix-x'),
            label: l10n.dashboardMatrixChip20X,
            onTap: () => AppNavigator.toMonthlyMatrix(context, openXTab: true),
          ),
        ],
      ),
      DashboardBentoModuleCard(
        key: const ValueKey('dashboard-module-analytics'),
        icon: Icons.insights_outlined,
        title: l10n.dashboardTeamAnalyticsTitle,
        subtitle: overview.balanceLabel != null
            ? l10n.dashboardBalanceSubtitle(overview.balanceLabel!)
            : l10n.dashboardTeamAnalyticsSubtitle,
        accentColor: DutyColorPalette.colorFor('METI', isDark: dark),
        badgeText: overview.balanceScore != null
            ? l10n.dashboardBalanceBadge(overview.balanceScore!)
            : null,
        onTap: () => AppNavigator.toTeamAnalytics(context),
        quickChips: [
          BentoQuickChip(
            key: const ValueKey('dashboard-chip-watch-roster'),
            label: l10n.dashboardWatchRosterChip,
            highlighted: true,
            onTap: () => AppNavigator.toWatchRoster(context),
          ),
        ],
      ),
      DashboardBentoModuleCard(
        key: const ValueKey('dashboard-module-temgundrap'),
        icon: Icons.table_chart_outlined,
        title: l10n.dashboardTemgundrapTitle,
        subtitle: overview.temgundrapIsDraft != null
            ? l10n.dashboardTemgundrapOpsSubtitle(overview.temgundrapOpCount)
            : l10n.dashboardTemgundrapSubtitle,
        accentColor: DutyColorPalette.colorFor('HAZIR KITA', isDark: dark),
        badgeText: overview.temgundrapIsDraft == null
            ? null
            : (overview.temgundrapIsDraft!
                ? l10n.dashboardTemgundrapDraftBadge
                : l10n.dashboardTemgundrapArchivedBadge),
        onTap: () => AppNavigator.toTemgundrap(context),
      ),
      DashboardBentoModuleCard(
        key: const ValueKey('dashboard-module-archive'),
        icon: Icons.inventory_2_outlined,
        title: l10n.activityArchive,
        subtitle: l10n.dashboardSearchAndReview,
        accentColor: DutyColorPalette.colorFor('DDE', isDark: dark),
        badgeText: overview.today.activeCardCount > 0
            ? l10n.dashboardCardsCountBadge(overview.today.activeCardCount)
            : null,
        onTap: () => AppNavigator.toActivityArchive(context),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DashboardBrandHeader(
              date: now,
              isAdmin: isAdmin,
              isBackupRecent: overview.isBackupRecent,
              onBackupTap: () => DashboardActions.openBackup(context, ref),
              onSettingsTap: () => DashboardSettings.showSettingsBottomSheet(
                context,
                ref,
                session?.username ?? l10n.commonUser,
                isAdmin,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final hPad = constraints.maxWidth < 360 ? 10.0 : 12.0;
                  final gap = constraints.maxHeight < 740 ? 7.0 : 9.0;
                  final scale =
                      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
                  final stackedPrimary =
                      isAdmin && (constraints.maxWidth < 330 || scale >= 1.35);
                  final hasClipboard = isAdmin && clipboardHint != null;
                  final baseMin = wide
                      ? 470.0
                      : (stackedPrimary ? 655.0 : 565.0);
                  final minHeight =
                      baseMin + (scale - 1.0) * 300.0 + (hasClipboard ? 56.0 : 0.0);
                  final effectiveHeight = wide
                      ? math.max(minHeight, math.min(constraints.maxHeight, 740.0))
                      : math.max(constraints.maxHeight, minHeight);

                  return SingleChildScrollView(
                    key: const ValueKey('dashboard-bento-scroll'),
                    child: SizedBox(
                      height: effectiveHeight,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 8),
                        child: ResponsiveCenter(
                          maxWidth: 960,
                          padding: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DashboardDayPlanCard(
                                overview: overview,
                                showingTomorrow: showingTomorrow,
                                pendingConflictCount: pendingList.length,
                                isAdmin: isAdmin,
                                onSelectTomorrow: (v) =>
                                    setState(() => _manualTomorrowSelection = v),
                                onPendingTap: () =>
                                    AppNavigator.toPendingApprovals(context),
                                onExportTomorrowTap: () =>
                                    AppNavigator.toRosterOutput(
                                  context,
                                  initialDate: overview.tomorrow.dateIso,
                                ),
                                onCardTap: (plan, item) =>
                                    DashboardActions.handleDayCardTap(
                                  context,
                                  ref,
                                  plan: plan,
                                  item: item,
                                  isAdmin: isAdmin,
                                ),
                                onUnassignedTap: (plan) =>
                                    showDashboardUnassignedSheet(
                                  context,
                                  plan: plan,
                                  squadNames: overview.squadNames,
                                ),
                              ),
                              if (hasClipboard) ...[
                                SizedBox(height: gap),
                                DashboardClipboardBanner(
                                  onTap: () => DashboardActions.openTextImport(
                                    context,
                                    ref,
                                    initialText: clipboardHint.rawText,
                                  ),
                                  onDismiss: () => ref
                                      .read(
                                        dismissedClipboardFingerprintProvider
                                            .notifier,
                                      )
                                      .state = clipboardHint.fingerprint,
                                ),
                              ],
                              SizedBox(height: gap),
                              Expanded(
                                flex: stackedPrimary ? 13 : 9,
                                child: DashboardPrimaryBentoRow(
                                  isAdmin: isAdmin,
                                  activeCardCount: activePlan.activeCardCount,
                                  onActivityFormTap: () => AppNavigator.toActivityForm(
                                    context,
                                    initialDate: activePlan.date,
                                  ),
                                  onTextImportTap: () => DashboardActions.openTextImport(context, ref),
                                  onImageImportTap: () => DashboardActions.openImageImport(context, ref),
                                ),
                              ),
                              SizedBox(height: gap),
                              Expanded(
                                flex: wide ? 10 : 20,
                                child: _BentoModuleGrid(
                                  cards: moduleCards,
                                  columns: wide ? 4 : 2,
                                  gap: gap,
                                ),
                              ),
                              SizedBox(height: gap),
                              DashboardBottomDock(
                                personnelSubtitle: personnelSubtitle,
                                onPersonnelTap: () => AppNavigator.toPersonnelManagement(context),
                                onOutputCenterTap: () => AppNavigator.toRosterOutput(
                                  context,
                                  initialDate: activePlan.dateIso,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BentoModuleGrid extends StatelessWidget {
  const _BentoModuleGrid({
    required this.cards,
    required this.columns,
    required this.gap,
  });
  final List<Widget> cards;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final slice = cards.skip(i).take(columns).toList();
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      final rowFlex = (columns == 2 && i == 0) ? 12 : 9;
      rows.add(Expanded(
        flex: rowFlex,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var j = 0; j < slice.length; j++) ...[
              if (j > 0) SizedBox(width: gap),
              Expanded(child: slice[j]),
            ],
          ],
        ),
      ));
    }
    return Column(key: const ValueKey('dashboard-action-grid'), children: rows);
  }
}

@Preview(name: 'TEMGÜNDRAP Dashboard Kartı', group: 'Dashboard')
Widget temgundrapDashboardCardPreview() => MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: SizedBox(
              width: 180,
              height: 184,
              child: DashboardMenuCard(
                icon: Icons.table_chart_outlined,
                title: context.l10n.dashboardTemgundrapTitle,
                subtitle: context.l10n.dashboardTemgundrapSubtitle,
                tone: DashboardActionTone.neutral,
                onTap: _previewNoop,
              ),
            ),
          ),
        ),
      ),
    );

void _previewNoop() {}
