import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/presentation/widgets/daily_batch_output_sheet.dart';
import 'package:personelapp2/features/activity/presentation/widgets/roster_selected_cards.dart';
import 'package:personelapp2/features/activity/services/combined_heybet_excel_service.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';

class _SessionException implements Exception {}

Future<int?> _authorizedTeam(ProviderContainer container) async {
  final session = container.read(userSessionProvider);
  if (session == null) throw _SessionException();
  return container
      .read(activityRepositoryProvider)
      .requireOutputAuthority(session);
}

Future<List<MilitaryRosterRow>> _loadRosterRows(
  ProviderContainer container,
  String date,
  List<GunlukFaaliyetTableData> sources,
  int? selectedSquadId,
) async {
  final db = container.read(databaseProvider);
  return db.transaction(() async {
    final team = await _authorizedTeam(container);
    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    return CombinedHeybetExcelService(db).buildSelected(
      date: date,
      sources: sources,
      personnelById: {for (final person in people) person.id: person},
      squadNames: {for (final squad in squads) squad.id: squad.timAdi},
      authorizedTeamId: team,
      selectedSquadId: selectedSquadId,
    );
  });
}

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
      final db = ref.read(databaseProvider);
      final lists = await db.transaction(() async {
        final service = CombinedHeybetExcelService(db);
        final team = await _authorizedTeam(
          ProviderScope.containerOf(context, listen: false),
        );
        final day = DateFormat('yyyy-MM-dd').parseStrict(date);
        final previous = DateFormat('yyyy-MM-dd')
            .format(DateTime(day.year, day.month, day.day - 1));
        return Future.wait([
          service.listActivitiesForDate(
            date,
            authorizedTeamId: team,
            selectedSquadId: widget.selectedSquadId,
          ),
          service.listActivitiesForDate(
            previous,
            authorizedTeamId: team,
            selectedSquadId: widget.selectedSquadId,
          ),
        ]);
      });
      if (!mounted || date != _date || generation != _loadGeneration) return;
      setState(() {
        _current = lists[0];
        _previous = lists[1];
        _currentIds.removeWhere((id) => !_current.any((card) => card.id == id));
        _previousIds.removeWhere(
          (id) => !_previous.any((card) => card.id == id),
        );
        _loading = false;
        _countsLoading = true;
        _cardPeople = {};
      });
      _loadCardCounts(date, generation, [...lists[0], ...lists[1]]);
    } catch (error) {
      if (mounted && date == _date && generation == _loadGeneration) {
        final message = switch (error) {
          _SessionException() => context.l10n.authSessionUnverified,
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
      _loadRosterRows(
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
        _loadRosterRows(container, date, sources, selectedSquadId);
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final List<MilitaryRosterRow> rows;
      try {
        rows = await loadRows();
      } finally {
        // Browser history can restore this screen before push's Future completes.
        if (mounted) setState(() => _working = false);
      }
      if (!mounted) return;
      if (rows.isEmpty) {
        setState(
          () => _error = context.l10n.rosterNoApprovedPersonnel,
        );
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
    final day = DateFormat('yyyy-MM-dd').parseStrict(_date);
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) return;
    final next = DateFormat('yyyy-MM-dd').format(picked);
    if (next == _date) return;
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

  void _applyDailyGroup(
    String groupName,
    List<int> currentIds,
    List<int> previousIds,
  ) {
    setState(() {
      _currentIds
        ..clear()
        ..addAll(
          currentIds.where((id) => _current.any((card) => card.id == id)),
        );
      _previousIds
        ..clear()
        ..addAll(
          previousIds.where((id) => _previous.any((card) => card.id == id)),
        );
      _error = null;
    });
    AppNotifications.success(context.l10n.dailyBatchGroupAppliedMessage(groupName));
  }

  Future<void> _openDailyBatchSheet() => showDailyBatchOutputSheet(
        context: context,
        date: _date,
        selectedSquadId: widget.selectedSquadId,
        onApplyGroup: _applyDailyGroup,
      );

  String _shortDate(DateTime day) => DateFormat('d MMM', 'tr').format(day);

  Widget _metric(String label, int count, bool ready) => Expanded(
      child: Text(
          '$label: ${ready ? context.l10n.collapsibleSquadPersonCount(count) : '—'}',
          style: Theme.of(context).textTheme.bodySmall));

  Widget _summary(bool ready) {
    final l10n = context.l10n;
    final today = _peopleFor(_currentIds);
    final yesterday = _peopleFor(_previousIds);
    final unique = {...today, ...yesterday}.length;
    final common = today.intersection(yesterday).length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(ready ? '$unique' : '—',
                  key: const Key('roster-total-people'),
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.rosterOutputUniquePeopleLabel)),
              Text(l10n.rosterOutputCardCount(
                  _currentIds.length + _previousIds.length)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              _metric(l10n.rosterOutputTodayLabel, today.length, ready),
              _metric(
                  l10n.rosterOutputPreviousDayLabel, yesterday.length, ready)
            ]),
            const SizedBox(height: 6),
            Text(
                ready
                    ? _currentIds.isEmpty && _previousIds.isEmpty
                        ? l10n.rosterOutputCountUpdatesHint
                        : common == 0
                            ? l10n.rosterOutputNoCommonPeople
                            : l10n.rosterOutputCommonPeopleOnce(common)
                    : _countsLoading
                        ? l10n.rosterOutputCalculatingCounts
                        : l10n.rosterOutputCountsFailed,
                style: Theme.of(context).textTheme.bodySmall),
          ])),
    );
  }

  Widget _dayTab(String tabKey, String label, String date, int count,
          bool selected, VoidCallback onTap) =>
      Expanded(
        child: Material(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : VisualPalette.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: Key(tabKey),
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
              child: Column(children: [
                Text('$label · $date',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : null)),
                Text(context.l10n.rosterOutputSelectedCardCount(count),
                    style: TextStyle(
                        fontSize: 10,
                        color: selected
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : null)),
              ]),
            ),
          ),
        ),
      );

  Widget _cardTile(
      GunlukFaaliyetTableData card, List<int> ids, String prefix, bool ready) {
    final selected = ids.contains(card.id);
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.30)
            : colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          side: BorderSide(
              color: selected
                  ? colors.primary.withValues(alpha: 0.65)
                  : colors.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          key: ValueKey(selected
              ? 'selected-card-${card.id}'
              : '$prefix-activity-${card.id}'),
          onTap: _working
              ? null
              : () => setState(() {
                    if (selected) {
                      ids.remove(card.id);
                    } else {
                      ids.add(card.id);
                    }
                  }),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(selected ? Icons.check : Icons.add,
                    size: 22,
                    color:
                        selected ? colors.onPrimary : colors.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(card.faaliyetAdi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                        selected
                            ? context.l10n.rosterOutputAddedToOutput
                            : context.l10n.rosterOutputTapToAdd,
                        style: TextStyle(
                            fontSize: 11, color: colors.onSurfaceVariant)),
                  ])),
              const SizedBox(width: 8),
              Text(
                  ready
                      ? context.l10n.collapsibleSquadPersonCount(
                          _cardPeople[card.id]!.length)
                      : '—',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.primary : colors.onSurface)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                      Row(children: [
                        Expanded(
                            child: Text(
                                context.l10n.rosterOutputSelectedDateHeader,
                                style: const TextStyle(
                                    fontSize: 11, letterSpacing: 1.1))),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 176),
                          child: OutlinedButton.icon(
                            key: const Key('roster-date'),
                            onPressed: _working ? null : _pickDate,
                            icon: const Icon(Icons.calendar_today_outlined,
                                size: 16),
                            label: Text(
                              DateFormat(
                                MediaQuery.sizeOf(context).width < 360
                                    ? 'dd.MM.yyyy'
                                    : 'd MMMM yyyy',
                                'tr',
                              ).format(
                                  DateFormat('yyyy-MM-dd').parseStrict(_date)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      _summary(_selectedCountsReady),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          key: const Key('roster-daily-batch'),
                          onPressed: _working ? null : _openDailyBatchSheet,
                          icon: const Icon(Icons.layers_outlined, size: 18),
                          label: Text(context.l10n.dailyBatchTitle),
                        ),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      if (_error != null)
                        TextButton(
                          onPressed: _working
                              ? null
                              : () {
                                  setState(() {
                                    _loading = true;
                                    _error = null;
                                  });
                                  _loadCards();
                                },
                          child: Text(context.l10n.rosterReload),
                        ),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(
                            child: Text(
                                context.l10n.rosterOutputSelectCardsTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700))),
                        TextButton(
                          key: const Key('roster-sort'),
                          onPressed: _currentIds.isEmpty && _previousIds.isEmpty
                              ? null
                              : () => setState(() => _showOrder = !_showOrder),
                          child: Text(_showOrder
                              ? context.l10n.rosterOutputCloseSorting
                              : MediaQuery.sizeOf(context).width < 360
                                  ? context.l10n.rosterOutputSortShort
                                  : context.l10n.rosterOutputSortSelected),
                        ),
                      ]),
                      if (_showOrder) ...[
                        Text(context.l10n.rosterReorderHint,
                            style: Theme.of(context).textTheme.bodySmall),
                        RosterSelectedCards(
                          title: context.l10n.rosterSameDayOutputOrder,
                          cards: _ordered(_current, _currentIds),
                          startNumber: 1,
                          onRemove: _remove,
                          onReorder: (a, b) => _reorder(_currentIds, a, b),
                          enabled: !_working,
                        ),
                        RosterSelectedCards(
                          title: context.l10n.rosterPreviousDayOutputOrder,
                          cards: _ordered(_previous, _previousIds),
                          startNumber: _currentIds.length + 1,
                          onRemove: _remove,
                          onReorder: (a, b) => _reorder(_previousIds, a, b),
                          enabled: !_working,
                        ),
                      ],
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(children: [
                          _dayTab(
                              'roster-today-tab',
                              context.l10n.rosterOutputTodayLabel,
                              _shortDate(DateTime.parse(_date)),
                              _currentIds.length,
                              !_showPreviousDay,
                              () => setState(() => _showPreviousDay = false)),
                          _dayTab(
                              'roster-previous-tab',
                              context.l10n.rosterOutputPreviousDayLabel,
                              _shortDate(DateTime.parse(_date)
                                  .subtract(const Duration(days: 1))),
                              _previousIds.length,
                              _showPreviousDay,
                              () => setState(() => _showPreviousDay = true)),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                            child: Text(
                                _showPreviousDay
                                    ? context.l10n.rosterOutputPreviousDayCards
                                    : context.l10n.rosterOutputTodayCards,
                                style: Theme.of(context).textTheme.bodySmall)),
                        Text(
                            context.l10n.rosterOutputSelectedCount(
                                _showPreviousDay
                                    ? _previousIds.length
                                    : _currentIds.length),
                            style: Theme.of(context).textTheme.bodySmall),
                      ]),
                      const SizedBox(height: 8),
                      if ((_showPreviousDay ? _previous : _current).isEmpty)
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(context.l10n.rosterNoCardsForDay)),
                      for (final card
                          in _showPreviousDay ? _previous : _current)
                        _cardTile(
                            card,
                            _showPreviousDay ? _previousIds : _currentIds,
                            _showPreviousDay ? 'previous' : 'current',
                            _cardPeople.containsKey(card.id)),
                      const SizedBox(height: 4),
                      Text(
                          context.l10n.rosterOutputTwoDaysFooter,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              key: const Key('roster-preview'),
              onPressed: _loading ||
                      _working ||
                      _currentIds.isEmpty && _previousIds.isEmpty
                  ? null
                  : _preview,
              icon: const Icon(Icons.preview_outlined),
              label: Text(_working
                  ? context.l10n.rosterPreparing
                  : _selectedCountsReady
                      ? context.l10n.rosterOutputPreviewWithPeople(_peopleFor([
                          ..._currentIds,
                          ..._previousIds
                        ]).length)
                      : context.l10n.rosterPreviewWithCount(
                          _currentIds.length + _previousIds.length)),
            ),
          ),
        ),
      );
}
