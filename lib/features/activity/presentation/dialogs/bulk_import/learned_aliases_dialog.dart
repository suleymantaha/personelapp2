import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'staged_bulk_import.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:flutter/widget_previews.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/utils/military_structure_helper.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';

class LearnedAliasesDialog extends ConsumerStatefulWidget {
  const LearnedAliasesDialog({
    required this.database,
    super.key,
  });

  final AppDatabase database;

  static Future<void> show(BuildContext context, AppDatabase database) {
    return showDialog<void>(
      context: context,
      builder: (_) => LearnedAliasesDialog(database: database),
    );
  }

  @override
  ConsumerState<LearnedAliasesDialog> createState() =>
      _LearnedAliasesDialogState();
}

class _LearnedAliasesDialogState extends ConsumerState<LearnedAliasesDialog> {
  final TextEditingController _searchController = TextEditingController();
  late BulkImportLearningService _learningService;
  List<LearnedAliasItem> _allAliases = [];
  bool _isLoading = true;
  StreamSubscription<dynamic>? _authoritySubscription;
  String _searchQuery = '';

  /// Teams the user opened. Every group starts collapsed so the dialog opens
  /// as a short list of teams instead of hundreds of aliases.
  final Set<String> _expandedSquads = {};

  @override
  void initState() {
    super.initState();
    _learningService = BulkImportLearningService(widget.database);
    _loadData();
    _authoritySubscription = widget.database.tableUpdates().listen((_) {
      if (mounted) unawaited(_loadData());
    });
  }

  @override
  void dispose() {
    unawaited(_authoritySubscription?.cancel());
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final actor = ref.read(userSessionProvider);
    var list = <LearnedAliasItem>[];
    if (actor?.isAdmin == true) {
      try {
        await StagedBulkImport.requireActor(widget.database, actor);
        list = await _learningService.getAliasList();
      } on StateError {
        list = [];
      }
    }
    if (actor != ref.read(userSessionProvider)) list = [];
    if (mounted) {
      setState(() {
        _allAliases = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteAlias(LearnedAliasItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.bulkImportDeleteAliasTitle),
        content: Text(
          context.l10n.bulkImportAliasDeleteConfirm(
            item.gorunenTakmaAd,
            '${item.personelRutbe ?? ''} ${item.personelAdSoyad}'.trim(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.commonCancel.toUpperCase()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.rejectedColor,
              foregroundColor: context.onStatusColor(context.rejectedColor),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.bulkImportDeleteAliasAction),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      final sessionChangedMsg = context.l10n.bulkImportSessionChangedError;
      final actor = ref.read(userSessionProvider);
      if (actor?.isAdmin != true) return;
      try {
        await widget.database.transaction(() async {
          await StagedBulkImport.requireActor(widget.database, actor);
          if (actor != ref.read(userSessionProvider)) throw StateError(sessionChangedMsg);
          await _learningService.deleteAlias(item.id);
        });
        if (!mounted) return;
        await _loadData();
        if (mounted) {
          AppNotifications.info(context.l10n.bulkImportAliasDeletedMessage(item.gorunenTakmaAd), duration: const Duration(seconds: 2));
        }
      } catch (e) { if (mounted) AppNotifications.error('$e'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = (ref.watch(userSessionProvider)?.isAdmin == true
            ? _allAliases
            : <LearnedAliasItem>[])
        .where((item) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = BulkImportLearningService.normalizeName(_searchQuery);
      final rawNorm =
          BulkImportLearningService.normalizeName(item.gorunenTakmaAd);
      final targetNorm =
          BulkImportLearningService.normalizeName(item.personelAdSoyad);
      final squadNorm = BulkImportLearningService.normalizeName(
        item.personelTimAdi ?? '',
      );
      return rawNorm.contains(q) ||
          targetNorm.contains(q) ||
          (squadNorm.isNotEmpty && squadNorm.contains(q));
    }).toList();
    // A search should reveal its hits without extra taps.
    final isSearching = _searchQuery.trim().isNotEmpty;
    final rows = _buildRowsGroupedBySquad(
      filtered,
      unassignedTitle: context.l10n.bulkImportUnassignedPersonnelTitle,
      isExpanded: (squad) => isSearching || _expandedSquads.contains(squad),
    );
    final size = MediaQuery.sizeOf(context);
    final isMobile = size.width < 600;
    final radius = isMobile ? 0.0 : 20.0;

    return Dialog(
      insetPadding: isMobile ? EdgeInsets.zero : null,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isMobile ? size.width : 650,
          maxHeight: isMobile ? size.height : size.height * 0.85,
        ),
        child: SizedBox(
          width: isMobile ? size.width : null,
          height: isMobile ? size.height : null,
          child: SafeArea(
            top: isMobile,
            bottom: isMobile,
            child: Column(
              children: [
                // Üst Başlık Barı (Header Bar)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 20,
                    vertical: isMobile ? 12 : 16,
                  ),
                  color: context.accentOrOlive,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.onAccentOrOlive.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.psychology_rounded,
                          color: context.onAccentOrOlive,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.bulkImportSystemMemoryTitle,
                              style: TextStyle(
                                color: context.onAccentOrOlive,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              context.l10n.bulkImportLearnedAliasCount(
                                _allAliases.length,
                              ),
                              style: TextStyle(
                                color: context.onAccentOrOlive,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: context.onAccentOrOlive),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                // Arama Çubuğu (Search Bar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: isMobile
                          ? context.l10n.bulkImportSearchAliasShortHint
                          : context.l10n.bulkImportSearchAliasHint,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // Liste İçi İçerik (List / Loading / Empty State)
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _searchQuery.isNotEmpty
                                          ? Icons.search_off_rounded
                                          : Icons.auto_awesome_outlined,
                                      size: 48,
                                      color: context.textMuted,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? context.l10n
                                              .bulkImportNoMatchingAliasFound
                                          : context.l10n
                                              .bulkImportNoLearnedAliasesDesc,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: rows.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, index) {
                                final row = rows[index];
                                if (row is _SquadHeaderRow) {
                                  return _SquadHeader(
                                    title: row.title,
                                    count: row.count,
                                    isFirst: index == 0,
                                    expanded: row.expanded,
                                    onToggle: isSearching
                                        ? null
                                        : () => setState(() {
                                              if (!_expandedSquads
                                                  .remove(row.title)) {
                                                _expandedSquads.add(row.title);
                                              }
                                            }),
                                  );
                                }

                                final item = (row as _AliasRow).item;
                                final targetName =
                                    '${item.personelRutbe ?? ''} ${item.personelAdSoyad}'
                                        .trim();

                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: context.cardBorderColor,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: context.accentOrOlive
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.text_snippet_outlined,
                                          size: 18,
                                          color: context.accentOrOlive,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              context.l10n.bulkImportTextName,
                                              style: TextStyle(
                                                color: context.textMuted,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              item.gorunenTakmaAd,
                                              maxLines: 2,
                                              overflow: TextOverflow.fade,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              context.l10n
                                                  .bulkImportMatchedPersonnelLabel,
                                              style: TextStyle(
                                                color: context.textMuted,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              targetName,
                                              maxLines: 2,
                                              overflow: TextOverflow.fade,
                                              style: TextStyle(
                                                color: context.textMuted,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: context
                                            .l10n.bulkImportDeleteAliasTooltip,
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: context.rejectedColor,
                                          size: 20,
                                        ),
                                        onPressed: () => _deleteAlias(item),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),

                // Alt Kapat Butonu (Footer)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(context.l10n.commonClose.toUpperCase()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Groups aliases under the official team of the matched personnel.
///
/// Teams follow the official military order used elsewhere in the app, and
/// personnel without a team are collected at the end.
List<Object> _buildRowsGroupedBySquad(
  List<LearnedAliasItem> items, {
  required String unassignedTitle,
  required bool Function(String squad) isExpanded,
}) {
  final grouped = <String, List<LearnedAliasItem>>{};
  for (final item in items) {
    final squad = (item.personelTimAdi ?? '').trim();
    grouped
        .putIfAbsent(squad.isEmpty ? unassignedTitle : squad, () => [])
        .add(item);
  }

  final titles = grouped.keys.toList()
    ..sort((a, b) {
      if (a == unassignedTitle) return b == unassignedTitle ? 0 : 1;
      if (b == unassignedTitle) return -1;
      final weightA = MilitaryStructureHelper.getSquadOrderWeight(a);
      final weightB = MilitaryStructureHelper.getSquadOrderWeight(b);
      if (weightA != weightB) return weightA.compareTo(weightB);
      return a.compareTo(b);
    });

  final rows = <Object>[];
  for (final title in titles) {
    final members = grouped[title]!
      ..sort((a, b) {
        final rankOrder = getRankWeight(
          a.personelRutbe ?? '',
        ).compareTo(getRankWeight(b.personelRutbe ?? ''));
        if (rankOrder != 0) return rankOrder;
        final nameOrder = a.personelAdSoyad.compareTo(b.personelAdSoyad);
        if (nameOrder != 0) return nameOrder;
        return a.gorunenTakmaAd.compareTo(b.gorunenTakmaAd);
      });
    final expanded = isExpanded(title);
    rows.add(
      _SquadHeaderRow(
        title: title,
        count: members.length,
        expanded: expanded,
      ),
    );
    if (expanded) rows.addAll(members.map(_AliasRow.new));
  }
  return rows;
}

class _SquadHeaderRow {
  const _SquadHeaderRow({
    required this.title,
    required this.count,
    required this.expanded,
  });

  final String title;
  final int count;
  final bool expanded;
}

class _AliasRow {
  const _AliasRow(this.item);

  final LearnedAliasItem item;
}

class _SquadHeader extends StatelessWidget {
  const _SquadHeader({
    required this.title,
    required this.count,
    required this.isFirst,
    required this.expanded,
    this.onToggle,
  });

  final String title;
  final int count;
  final bool isFirst;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0, isFirst ? 0 : 6, 0, 0),
      child: Material(
        color: context.accentOrOlive.withValues(alpha: expanded ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('alias-squad-header-$title'),
          borderRadius: BorderRadius.circular(12),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.groups_2_outlined,
                  size: 17,
                  color: context.accentOrOlive,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: context.accentOrOlive,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.accentOrOlive.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: context.accentOrOlive,
                    ),
                  ),
                ),
                if (onToggle != null)
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: context.accentOrOlive,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Learned Aliases Dialog Preview')
Widget learnedAliasesDialogPreview() {
  return const MaterialApp(
    home: Scaffold(
      body: Center(
        child: Text('LearnedAliasesDialog Preview Placeholder'),
      ),
    ),
  );
}
