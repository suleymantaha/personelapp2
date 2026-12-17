import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/features/activity/presentation/widgets/roster_output_card_tile.dart';
import 'package:personelapp2/features/activity/presentation/widgets/roster_output_date_header.dart';
import 'package:personelapp2/features/activity/presentation/widgets/roster_output_summary_card.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_output_loader.dart';

class RosterOutputScreen extends ConsumerStatefulWidget {
  const RosterOutputScreen({
    super.key,
    required this.initialDate,
    this.selectedSquadId,
  });

  final String initialDate;
  final int? selectedSquadId;

  @override
  ConsumerState<RosterOutputScreen> createState() => _RosterOutputScreenState();
}

class _RosterOutputScreenState extends ConsumerState<RosterOutputScreen> {
  late String _date = widget.initialDate;
  List<GunlukFaaliyetTableData> _current = [];
  List<GunlukFaaliyetTableData> _previous = [];
  final _currentIds = <int>[];
  final _previousIds = <int>[];
  bool _loading = true;
  bool _working = false;
  bool _countsLoading = false;
  bool _showOrder = false;
  bool _showPreviousDay = false;
  Map<int, Set<int>> _cardPeople = {};
  int _loadGeneration = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final date = _date;
    final generation = ++_loadGeneration;
    try {
      final result = await loadRosterOutputDayCards(
        ProviderScope.containerOf(context, listen: false),
        date: date,
        selectedSquadId: widget.selectedSquadId,
      );
      if (!mounted || date != _date || generation != _loadGeneration) return;
      setState(() {
        _current = result.current;
        _previous = result.previous;
        _currentIds.removeWhere((id) => !_current.any((c) => c.id == id));
        _previousIds.removeWhere((id) => !_previous.any((c) => c.id == id));
        _loading = false;
        _countsLoading = true;
        _cardPeople = {};
      });
      _loadCardCounts(date, generation, [...result.current, ...result.previous]);
    } catch (error) {
      if (mounted && date == _date && generation == _loadGeneration) {
        final message = switch (error) {
          RosterOutputSessionException() => context.l10n.authSessionUnverified,
          _ => '$error',
        };
        setState(() {
          _error = message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadCardCounts(
    String date,
    int generation,
    List<GunlukFaaliyetTableData> cards,
  ) async {
    try {
      final entries = <int, Set<int>>{};
      for (final card in cards) {
        final rows = await _loadRows(date, [card]);
        entries[card.id] =
            rows.map((row) => row.personelId).whereType<int>().toSet();
        if (!mounted || date != _date || generation != _loadGeneration) return;
        setState(() => _cardPeople = {...entries});
      }
      if (!mounted || date != _date || generation != _loadGeneration) return;
      setState(() {
        _cardPeople = entries;
        _countsLoading = false;
      });
    } catch (_) {
      if (!mounted || date != _date || generation != _loadGeneration) return;
      setState(() => _countsLoading = false);
    }
  }

  Set<int> _peopleFor(Iterable<int> ids) => {
        for (final id in ids) ...?_cardPeople[id],
      };

  bool get _selectedCountsReady =>
      [..._currentIds, ..._previousIds].every(_cardPeople.containsKey);

  List<GunlukFaaliyetTableData> _ordered(
    List<GunlukFaaliyetTableData> available,
    List<int> ids,
  ) {
    final byId = {for (final card in available) card.id: card};
    return [for (final id in ids) byId[id]!];
  }

  Future<List<MilitaryRosterRow>> _loadRows(
    String date,
    List<GunlukFaaliyetTableData> sources,
  ) =>
      loadRosterOutputRows(
        ProviderScope.containerOf(context, listen: false),
        date,
        sources,
        widget.selectedSquadId,
      );

  Future<void> _preview() async {
    if (_working || _currentIds.isEmpty && _previousIds.isEmpty) return;
    final sources = [
      ..._ordered(_current, _currentIds),
      ..._ordered(_previous, _previousIds),
    ];
    final date = _date;
    final container = ProviderScope.containerOf(context, listen: false);
    final selectedSquadId = widget.selectedSquadId;
    Future<List<MilitaryRosterRow>> loadRows() =>
        loadRosterOutputRows(container, date, sources, selectedSquadId);
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final List<MilitaryRosterRow> rows;
      try {
        rows = await loadRows();
      } finally {
        if (mounted) setState(() => _working = false);
      }
      if (!mounted) return;
      if (rows.isEmpty) {
        setState(() => _error = context.l10n.rosterNoApprovedPersonnel);
        return;
      }
      await AppNavigator.toRosterOutputPreview(
        context,
        args: RosterOutputPreviewArgs(
          date: date,
          sources: sources,
          rows: rows,
          loadRows: loadRows,
        ),
      );
      if (mounted) _loadCards();
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  Future<void> _pickDate() async {
    final next = await pickRosterOutputDate(context, _date);
    if (!mounted || next == null || next == _date) return;
    setState(() {
      _date = next;
      _currentIds.clear();
      _previousIds.clear();
      _current = [];
      _previous = [];
      _error = null;
      _loading = true;
      _showPreviousDay = false;
      _showOrder = false;
      _cardPeople = {};
    });
    await _loadCards();
  }

  void _remove(int id) => setState(() {
        _currentIds.remove(id);
        _previousIds.remove(id);
      });

  void _reorder(List<int> ids, int oldIndex, int newIndex) => setState(() {
        ids.insert(newIndex, ids.removeAt(oldIndex));
      });

  void _toggleCard(List<int> ids, int id) => setState(() {
        if (!ids.remove(id)) ids.add(id);
      });

  String _shortDate(DateTime day) => DateFormat('d MMM', 'tr').format(day);

  @override
  Widget build(BuildContext context) {
    final todayPeople = _peopleFor(_currentIds);
    final yesterdayPeople = _peopleFor(_previousIds);
    final uniqueCount = {...todayPeople, ...yesterdayPeople}.length;
    final commonCount = todayPeople.intersection(yesterdayPeople).length;
    final hasSelection = _currentIds.isNotEmpty || _previousIds.isNotEmpty;
    final activeCards = _showPreviousDay ? _previous : _current;
    final activeIds = _showPreviousDay ? _previousIds : _currentIds;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.rosterOutputTitle),
        actions: [
          TextButton.icon(
            key: const Key('roster-monthly-batch'),
            onPressed: _working
                ? null
                : () => AppNavigator.toMonthlyBatchOutput(
                      context,
                      initialYearMonth: _date.substring(0, 7),
                      selectedSquadId: widget.selectedSquadId,
                    ),
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: Text(context.l10n.monthlyBatchOutputButtonLabel),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                  children: [
                    RosterOutputDateHeader(
                      date: _date,
                      working: _working,
                      onPickDate: _pickDate,
                    ),
                    const SizedBox(height: 12),
                    RosterOutputSummaryCard(
                      ready: _selectedCountsReady,
                      countsLoading: _countsLoading,
                      todayCount: todayPeople.length,
                      yesterdayCount: yesterdayPeople.length,
                      uniqueCount: uniqueCount,
                      commonCount: commonCount,
                      cardCount: _currentIds.length + _previousIds.length,
                      hasSelection: hasSelection,
                    ),
                    if (_error != null)
                      RosterOutputErrorBanner(
                        error: _error!,
                        working: _working,
                        onReload: () {
                          setState(() {
                            _loading = true;
                            _error = null;
                          });
                          _loadCards();
                        },
                      ),
                    const SizedBox(height: 20),
                    RosterOutputSortSection(
                      hasSelection: hasSelection,
                      showOrder: _showOrder,
                      working: _working,
                      currentCards: _ordered(_current, _currentIds),
                      previousCards: _ordered(_previous, _previousIds),
                      onToggleOrder: () =>
                          setState(() => _showOrder = !_showOrder),
                      onRemove: _remove,
                      onReorderCurrent: (a, b) => _reorder(_currentIds, a, b),
                      onReorderPrevious: (a, b) => _reorder(_previousIds, a, b),
                    ),
                    RosterOutputDayTabs(
                      todayDateLabel: _shortDate(DateTime.parse(_date)),
                      previousDateLabel: _shortDate(
                        DateTime.parse(_date).subtract(const Duration(days: 1)),
                      ),
                      todaySelectedCount: _currentIds.length,
                      previousSelectedCount: _previousIds.length,
                      showPreviousDay: _showPreviousDay,
                      onSelectToday: () =>
                          setState(() => _showPreviousDay = false),
                      onSelectPrevious: () =>
                          setState(() => _showPreviousDay = true),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: Text(
                          _showPreviousDay
                              ? context.l10n.rosterOutputPreviousDayCards
                              : context.l10n.rosterOutputTodayCards,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        context.l10n
                            .rosterOutputSelectedCount(activeIds.length),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ]),
                    const SizedBox(height: 8),
                    if (activeCards.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(context.l10n.rosterNoCardsForDay),
                      ),
                    for (final card in activeCards)
                      RosterOutputCardTile(
                        card: card,
                        selected: activeIds.contains(card.id),
                        prefix: _showPreviousDay ? 'previous' : 'current',
                        personCount: _cardPeople[card.id]?.length,
                        onTap: _working
                            ? null
                            : () => _toggleCard(activeIds, card.id),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.rosterOutputTwoDaysFooter,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: RosterOutputPreviewBar(
        enabled: !_loading && !_working && hasSelection,
        working: _working,
        countsReady: _selectedCountsReady,
        uniqueCount: uniqueCount,
        cardCount: _currentIds.length + _previousIds.length,
        onPressed: _preview,
      ),
    );
  }
}
