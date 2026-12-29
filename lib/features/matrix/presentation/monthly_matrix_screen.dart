import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/features/matrix/domain/matrix_personnel_order.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_actions.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_app_bar.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_desktop_view.dart';
import 'package:personelapp2/features/matrix/presentation/monthly_matrix_mobile_view.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_desktop_app_bar.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_mode_tabs.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_month_picker_dialog.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_toolbar_controls.dart';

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
  final Set<int?> _expandedTeamIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasSearch => _isMobileSearchOpen || _searchQuery.isNotEmpty;

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _dismissSearch() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    setState(() {
      _isMobileSearchOpen = false;
      _searchQuery = '';
    });
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  Future<void> _selectMonthYear() async {
    final chosen = await showMatrixMonthPickerDialog(
      context,
      initialMonth: _selectedMonth,
    );
    if (chosen != null && mounted) {
      setState(() => _selectedMonth = chosen);
    }
  }

  void _toggleDesktopTeam(int? teamId) {
    setState(() {
      if (!_expandedTeamIds.add(teamId)) _expandedTeamIds.remove(teamId);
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
    final session =
        resolveEffectiveMatrixSession(storedSession, authorizedTeam);
    final matrixData =
        matrixAsync.valueOrNull ?? const <int, Map<int, MatrixDayCell>>{};

    final availablePersonnel = personnelAsync.valueOrNull == null
        ? <PersonelTableData>[]
        : personnelAvailableToMatrixSession(
            personnelAsync.valueOrNull!,
            session,
            matrixData,
          );
    final visiblePersonnelCount = availablePersonnel
        .where((p) => matchesMatrixPersonnelSearch(p, _searchQuery))
        .length;

    final daysInMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      0,
    ).day;

    final canExport = !matrixAsync.isLoading &&
        !matrixAsync.hasError &&
        availablePersonnel.isNotEmpty;
    final onExport = !canExport
        ? null
        : () => exportMonthlyMatrix(
              context: context,
              ref: ref,
              selectedMonth: _selectedMonth,
              personnel: orderMatrixPersonnel(availablePersonnel, squads),
            );

    final body = _selectedTab == 1
        ? MatrixXTrackingTab(
            selectedMonth: _selectedMonth,
            personnel: personnelAsync.valueOrNull ?? const [],
            squads: squads,
            searchQuery: _searchQuery,
          )
        : _buildGridTab(
            context,
            yearMonthStr: yearMonthStr,
            personnelAsync: personnelAsync,
            matrixAsync: matrixAsync,
            squads: squads,
            session: session,
            daysInMonth: daysInMonth,
          );

    final tabbedBody = Column(
      children: [
        MatrixModeTabsBar(
          selectedTab: _selectedTab,
          onSelectTab: (tab) => setState(() => _selectedTab = tab),
        ),
        Expanded(child: body),
      ],
    );

    if (context.isMobile) {
      return _guardSearchBack(
        Scaffold(
          body: TurkishFlagWatermarkBackground(
            child: NestedScrollView(
              floatHeaderSlivers: true,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                buildMobileMatrixAppBar(
                  context: context,
                  selectedMonth: _selectedMonth,
                  searchController: _searchController,
                  searchQuery: _searchQuery,
                  isMobileSearchOpen: _isMobileSearchOpen,
                  totalPersonnelCount: availablePersonnel.length,
                  visiblePersonnelCount: visiblePersonnelCount,
                  onExport: onExport,
                  onChangeMonth: _changeMonth,
                  onSelectMonthYear: _selectMonthYear,
                  onSearchChanged: (v) => setState(() => _searchQuery = v),
                  onToggleMobileSearch: () {
                    if (_isMobileSearchOpen) {
                      _dismissSearch();
                    } else {
                      setState(() => _isMobileSearchOpen = true);
                    }
                  },
                  onClearSearch: _clearSearch,
                ),
              ],
              body: tabbedBody,
            ),
          ),
        ),
      );
    }

    return _guardSearchBack(
      Scaffold(
        appBar: buildDesktopMatrixAppBar(
          context: context,
          selectedMonth: _selectedMonth,
          searchController: _searchController,
          searchQuery: _searchQuery,
          totalPersonnelCount: availablePersonnel.length,
          visiblePersonnelCount: visiblePersonnelCount,
          onExport: onExport,
          onChangeMonth: _changeMonth,
          onSelectMonthYear: _selectMonthYear,
          onSearchChanged: (v) => setState(() => _searchQuery = v),
          onClearSearch: _clearSearch,
        ),
        body: TurkishFlagWatermarkBackground(child: tabbedBody),
      ),
    );
  }

  Widget _buildGridTab(
    BuildContext context, {
    required String yearMonthStr,
    required AsyncValue<List<PersonelTableData>> personnelAsync,
    required AsyncValue<Map<int, Map<int, MatrixDayCell>>> matrixAsync,
    required List<TimTableData> squads,
    required UserSessionState? session,
    required int daysInMonth,
  }) {
    if (matrixAsync.hasError && !matrixAsync.hasValue) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${context.l10n.commonError}: ${matrixAsync.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    ref.invalidate(monthlyMatrixProvider(yearMonthStr)),
                child: Text(context.l10n.commonTryAgain),
              ),
            ],
          ),
        ),
      );
    }
    if (matrixAsync.isLoading && !matrixAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    final matrixData =
        matrixAsync.valueOrNull ?? const <int, Map<int, MatrixDayCell>>{};

    return personnelAsync.when(
      data: (rawPersonnelList) {
        final filteredPersonnel = personnelAvailableToMatrixSession(
          rawPersonnelList,
          session,
          matrixData,
        ).where((p) => matchesMatrixPersonnelSearch(p, _searchQuery)).toList();
        final personnelList = orderMatrixPersonnel(filteredPersonnel, squads);

        if (personnelList.isEmpty) {
          return MatrixEmptyPersonnelState(
            hasQuery: _searchQuery.trim().isNotEmpty,
            onClearSearch: _clearSearch,
          );
        }

        final squadNames = {for (final squad in squads) squad.id: squad.timAdi};
        final groupedPersonnel = <int?, List<PersonelTableData>>{};
        for (final person in personnelList) {
          final groupTimId =
              displayTeamIdForMatrixMonth(person, _selectedMonth, matrixData);
          groupedPersonnel.putIfAbsent(groupTimId, () => []).add(person);
        }

        void onOpenTeamCalendar(int teamId, String teamName) =>
            openMatrixTeamCalendar(
              context: context,
              ref: ref,
              selectedMonth: _selectedMonth,
              timId: teamId,
              timAdi: teamName,
            );

        void onTapCell(
          PersonelTableData person,
          int day,
          MatrixDayCell? cell,
          Map<int, MatrixDayCell> statusByDay,
        ) =>
            openMatrixCellDetails(
              context: context,
              ref: ref,
              selectedMonth: _selectedMonth,
              person: person,
              day: day,
              cell: cell,
              statusByDay: statusByDay,
            );

        if (context.isMobile) {
          return MonthlyMatrixMobileView(
            groupedPersonnel: groupedPersonnel,
            squadNames: squadNames,
            personnelList: personnelList,
            matrixData: matrixData,
            selectedMonth: _selectedMonth,
            daysInMonth: daysInMonth,
            session: session,
            onOpenTeamCalendar: onOpenTeamCalendar,
            onTapCell: onTapCell,
          );
        }

        return MonthlyMatrixDesktopView(
          groupedPersonnel: groupedPersonnel,
          squadNames: squadNames,
          matrixData: matrixData,
          selectedMonth: _selectedMonth,
          daysInMonth: daysInMonth,
          expandedTeamIds: _expandedTeamIds,
          onToggleTeam: _toggleDesktopTeam,
          onOpenTeamCalendar: onOpenTeamCalendar,
          onTapCell: onTapCell,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) =>
          Center(child: Text('${context.l10n.commonError}: $err')),
    );
  }
}
