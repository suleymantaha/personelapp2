import 'package:personelapp2/core/theme/visual_palette.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_personnel_order.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_day_management_sheet.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_interactive_calendar.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/team_duty_calendar_modal.dart';
import 'package:personelapp2/features/matrix/services/excel_xml_generator.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';

part 'monthly_matrix_actions.dart';
part 'monthly_matrix_app_bar.dart';
part 'monthly_matrix_mobile_view.dart';
part 'monthly_matrix_desktop_view.dart';

class MonthlyMatrixScreen extends ConsumerStatefulWidget {
  const MonthlyMatrixScreen({this.initialTab = 0, super.key});

  final int initialTab;

  @override
  ConsumerState<MonthlyMatrixScreen> createState() =>
      _MonthlyMatrixScreenState();
}

class _MonthlyMatrixScreenState extends ConsumerState<MonthlyMatrixScreen> {
  DateTime _selectedMonth = DateTime.now();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isMobileSearchOpen = false;
  late int _selectedTab = widget.initialTab.clamp(0, 1);

  // Her bir timin açık/kapalı durumunu takip eden Set (null = timsiz)
  final Set<int?> _expandedTeamIds = {};

  String _getAbbreviation(MatrixDayCell? cell) => cell?.displayCode ?? '-';

  void _updateState(VoidCallback callback) => setState(callback);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasSearch => _isMobileSearchOpen || _searchQuery.isNotEmpty;

  void _dismissSearch() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    setState(() {
      _isMobileSearchOpen = false;
      _searchQuery = '';
    });
  }

  Widget _guardSearchBack(Widget child) => PopScope(
        canPop: !_hasSearch,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _hasSearch) _dismissSearch();
        },
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final yearMonthStr = DateFormat('yyyy-MM').format(_selectedMonth);
    final personnelAsync = ref.watch(historicalPersonnelProvider);
    final squads = ref.watch(allSquadsProvider).valueOrNull ?? const [];
    final matrixAsync = ref.watch(monthlyMatrixProvider(yearMonthStr));
    final storedSession = ref.watch(userSessionProvider);
    final authorizedTeam = storedSession?.isAdmin == false
        ? ref.watch(commanderAuthorityProvider).valueOrNull
        : null;
    final session = storedSession != null && !storedSession.isAdmin
        ? UserSessionState(
            username: storedSession.username,
            role: storedSession.role,
            timId: authorizedTeam)
        : storedSession;
    final matrixData = matrixAsync.isLoading
        ? <int, Map<int, MatrixDayCell>>{}
        : matrixAsync.valueOrNull ?? {};

    final availablePersonnel = personnelAsync.valueOrNull == null
        ? <PersonelTableData>[]
        : _personnelAvailableToSession(
            personnelAsync.valueOrNull!, session, matrixData);
    final visiblePersonnelCount =
        availablePersonnel.where(_matchesPersonnelSearch).length;

    final daysInMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      0,
    ).day;

    final onExport = availablePersonnel.isEmpty
        ? null
        : () => _exportMatrix(
              personnel: orderMatrixPersonnel(availablePersonnel, squads),
              matrixData: matrixData,
            );
    final body = _selectedTab == 1
        ? _buildXTrackingTab(
            context,
            personnel: personnelAsync.valueOrNull ?? const [],
            squads: squads,
          )
        : personnelAsync.when(
      data: (rawPersonnelList) {
        final filteredPersonnel = _personnelAvailableToSession(
          rawPersonnelList,
          session,
          matrixData,
        ).where(_matchesPersonnelSearch).toList();
        final personnelList = orderMatrixPersonnel(filteredPersonnel, squads);

        if (personnelList.isEmpty) {
          return _buildEmptyPersonnelState(context);
        }

        final squadNames = {
          for (final squad in squads) squad.id: squad.timAdi,
        };

        // Personnel'i tim bazlı grupla (person.timId mutasyona uğratılmadan)
        final groupedPersonnel = <int?, List<PersonelTableData>>{};
        for (final person in personnelList) {
          final groupTimId = _displayTeamIdForMonth(person, matrixData);
          groupedPersonnel.putIfAbsent(groupTimId, () => []).add(person);
        }

        final mobileBody = _buildMonthlyMobileBody(
          context: context,
          groupedPersonnel: groupedPersonnel,
          squadNames: squadNames,
          personnelList: personnelList,
          matrixData: matrixData,
          daysInMonth: daysInMonth,
          session: session,
        );
        if (mobileBody != null) return mobileBody;

        return _buildMonthlyDesktopBody(
          context: context,
          groupedPersonnel: groupedPersonnel,
          squadNames: squadNames,
          personnelList: personnelList,
          matrixData: matrixData,
          daysInMonth: daysInMonth,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, st) =>
          Center(child: Text('${context.l10n.commonError}: $err')),
    );

    final tabbedBody = Column(
      children: [
        _buildModeTabs(context),
        Expanded(child: body),
      ],
    );

    if (context.isMobile) {
      return _guardSearchBack(Scaffold(
        body: TurkishFlagWatermarkBackground(
          child: NestedScrollView(
            floatHeaderSlivers: true,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildMobileMatrixAppBar(
                context: context,
                totalPersonnelCount: availablePersonnel.length,
                visiblePersonnelCount: visiblePersonnelCount,
                onExport: onExport,
              ),
            ],
            body: tabbedBody,
          ),
        ),
      ));
    }

    return _guardSearchBack(Scaffold(
      appBar: _buildMatrixAppBar(
        context: context,
        totalPersonnelCount: availablePersonnel.length,
        visiblePersonnelCount: visiblePersonnelCount,
        onExport: onExport,
      ),
      body: TurkishFlagWatermarkBackground(
        child: tabbedBody,
      ),
    ));
  }

  Widget _buildModeTabs(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Row(
          children: [
            for (final tab in [
              (
                0,
                'grid',
                context.l10n.monthlyMatrixTabGrid,
                Icons.grid_on_rounded,
              ),
              (
                1,
                'x',
                context.l10n.monthlyMatrixTabXTracking,
                Icons.bar_chart_rounded,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: ValueKey('matrix-tab-${tab.$2}'),
                  avatar: Icon(
                    tab.$4,
                    size: 16,
                    color: _selectedTab == tab.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(tab.$3),
                  selected: _selectedTab == tab.$1,
                  selectedColor: scheme.primaryContainer,
                  checkmarkColor: scheme.onPrimaryContainer,
                  labelStyle: TextStyle(
                    color: _selectedTab == tab.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    fontWeight: _selectedTab == tab.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _selectedTab = tab.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildXTrackingTab(
    BuildContext context, {
    required List<PersonelTableData> personnel,
    required List<TimTableData> squads,
  }) {
    final start = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final end = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final fmt = DateFormat('yyyy-MM-dd');
    final filter = AnalyticsFilter(
      start: fmt.format(start),
      end: fmt.format(end),
    );
    final analyticsAsync = ref.watch(teamAnalyticsProvider(filter));
    return analyticsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('${context.l10n.commonError}: $err'),
        ),
      ),
      data: (data) {
        final summary = AnalyticsExecutiveSummary.fromAnalytics(data);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                PersonnelXView(
                  summary: summary,
                  personnel: personnel,
                  squads: squads,
                  showMatrixButton: false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
