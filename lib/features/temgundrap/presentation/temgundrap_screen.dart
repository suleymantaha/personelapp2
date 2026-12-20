import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_document_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_hub_widgets.dart';

enum _TemgundrapSection { daily, archive }

class TemgundrapScreen extends StatefulWidget {
  const TemgundrapScreen({super.key});

  @override
  State<TemgundrapScreen> createState() => _TemgundrapScreenState();
}

class _TemgundrapScreenState extends State<TemgundrapScreen> {
  final _repository = TemgundrapRepository();
  late Future<List<TemgundrapDocument>> _documents;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  _TemgundrapSection _section = _TemgundrapSection.daily;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _documents = _repository.getAll();
  }

  Future<void> _refresh() async {
    setState(_reload);
    try {
      await _documents;
    } catch (error) {
      if (mounted) AppNotifications.error(context.l10n.temgundrapFailedToLoad('$error'));
    }
  }

  Future<void> _openForm([TemgundrapDocument? document]) async {
    final changed = await AppNavigator.toTemgundrapForm(
      context,
      document: document,
      date: document?.date ?? _selectedDate,
    );
    if (changed == true && mounted) setState(_reload);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateUtils.dateOnly(picked));
    }
  }

  void _changeDay(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
  }

  Future<void> _setArchived(TemgundrapDocument document, {required bool archived}) async {
    try {
      await _repository.save(document.copyWith(isDraft: !archived, updatedAt: DateTime.now()));
      if (!mounted) return;
      setState(_reload);
      AppNotifications.info(
        archived ? context.l10n.temgundrapArchivedSuccess : context.l10n.temgundrapUnarchivedSuccess,
      );
    } catch (error) {
      if (mounted) AppNotifications.error(context.l10n.temgundrapUpdateFailed('$error'));
    }
  }

  Future<void> _delete(TemgundrapDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.temgundrapDeleteTitle),
        content: Text(dialogContext.l10n.temgundrapDeleteContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(dialogContext.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(dialogContext.l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.delete(document.id);
      if (mounted) setState(_reload);
    } catch (error) {
      if (mounted) AppNotifications.error(context.l10n.temgundrapDeleteFailed('$error'));
    }
  }

  Future<void> _showDocumentActions(TemgundrapDocument document) async {
    final l10n = context.l10n;
    final action = await showModernActionSheet<String>(
      context,
      title: l10n.temgundrapActionsTitle,
      subtitle: _formatDate(document.date),
      icon: Icons.description_outlined,
      options: [
        ModernActionOption(
          value: 'edit',
          title: l10n.commonEdit,
          subtitle: l10n.temgundrapEditSubtitle,
          icon: Icons.edit_outlined,
        ),
        if (document.isDraft)
          ModernActionOption(
            value: 'archive',
            title: l10n.temgundrapArchiveOption,
            subtitle: l10n.temgundrapArchiveSubtitle,
            icon: Icons.archive_outlined,
          )
        else
          ModernActionOption(
            value: 'restore',
            title: l10n.temgundrapRestoreOption,
            subtitle: l10n.temgundrapRestoreSubtitle,
            icon: Icons.unarchive_outlined,
          ),
        ModernActionOption(
          value: 'delete',
          title: l10n.commonDelete,
          subtitle: l10n.temgundrapDeleteSubtitle,
          icon: Icons.delete_outline,
          isDestructive: true,
        ),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _openForm(document);
      case 'archive':
        await _setArchived(document, archived: true);
      case 'restore':
        await _setArchived(document, archived: false);
      case 'delete':
        await _delete(document);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<TemgundrapDocument>>(
        future: _documents,
        builder: (context, snapshot) {
          final documents = snapshot.data ?? const [];
          final isDaily = _section == _TemgundrapSection.daily;
          final visible = documents
              .where((d) => DateUtils.isSameDay(d.date, _selectedDate) && (isDaily ? d.isDraft : !d.isDraft))
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          final draftCount = documents.where((d) => d.isDraft).length;
          final archiveCount = documents.length - draftCount;
          final docDates = {
            for (final doc in documents)
              if (isDaily ? doc.isDraft : !doc.isDraft) TemgundrapWeekStrip.dateKey(doc.date),
          };
          final isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());

          return Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: Text(isDaily ? context.l10n.temgundrapDailyTitle : context.l10n.temgundrapArchiveTitle),
              actions: [
                if (!isToday)
                  IconButton(
                    key: const Key('temgundrap-today'),
                    tooltip: context.l10n.temgundrapBackToToday,
                    onPressed: () => setState(() => _selectedDate = DateUtils.dateOnly(DateTime.now())),
                    icon: const Icon(Icons.today_outlined),
                  ),
                IconButton(
                  key: const Key('temgundrap-date-picker'),
                  tooltip: context.l10n.temgundrapPickDateTooltip,
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
            ),
            floatingActionButton: (isDaily && visible.isNotEmpty)
                ? FloatingActionButton.extended(
                    key: const Key('new-temgundrap-document-fab'),
                    onPressed: _openForm,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.temgundrapNewDocument),
                  )
                : null,
            body: () {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return AppErrorState(
                  title: context.l10n.temgundrapFailedToLoadDocs,
                  error: '${snapshot.error}',
                  onRetry: () => setState(_reload),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    context.isMobile ? AppSpacing.compactPagePadding : AppSpacing.widePagePadding,
                    AppSpacing.sm,
                    context.isMobile ? AppSpacing.compactPagePadding : AppSpacing.widePagePadding,
                    96,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSpacing.readableContentWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SectionSwitcher(
                            section: _section,
                            draftCount: draftCount,
                            archiveCount: archiveCount,
                            onChanged: (section) => setState(() => _section = section),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _CompactDateHeader(
                            date: _selectedDate,
                            documentDates: docDates,
                            onSelectDate: (d) => setState(() => _selectedDate = DateUtils.dateOnly(d)),
                            onPrevious: () => _changeDay(-1),
                            onNext: () => _changeDay(1),
                            onPick: _pickDate,
                          ),
                          if (visible.isNotEmpty) ...[
                            TemgundrapSummaryBento(documents: visible),
                            const SizedBox(height: AppSpacing.xs),
                            TemgundrapDocumentList(
                              documents: visible,
                              onOpen: (doc) => AppNavigator.toTemgundrapPreview(context, document: doc),
                              onActions: _showDocumentActions,
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.lg),
                              child: _EmptySection(
                                section: _section,
                                date: _selectedDate,
                                onCreate: _openForm,
                                onPickDate: _pickDate,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }(),
          );
        },
      );
}

class _SectionSwitcher extends StatelessWidget {
  const _SectionSwitcher({
    required this.section,
    required this.draftCount,
    required this.archiveCount,
    required this.onChanged,
  });

  final _TemgundrapSection section;
  final int draftCount;
  final int archiveCount;
  final ValueChanged<_TemgundrapSection> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<_TemgundrapSection>(
        segments: [
          ButtonSegment(
            value: _TemgundrapSection.daily,
            icon: const Icon(Icons.edit_calendar_outlined, size: 18),
            label: Text(
              context.l10n.temgundrapDailyWithCount(draftCount),
              key: const Key('temgundrap-daily-tab'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ButtonSegment(
            value: _TemgundrapSection.archive,
            icon: const Icon(Icons.inventory_2_outlined, size: 18),
            label: Text(
              context.l10n.temgundrapArchiveWithCount(archiveCount),
              key: const Key('temgundrap-archive-tab'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        selected: {section},
        showSelectedIcon: false,
        onSelectionChanged: (selection) => onChanged(selection.first),
      );
}

class _CompactDateHeader extends StatelessWidget {
  const _CompactDateHeader({
    required this.date,
    required this.documentDates,
    required this.onSelectDate,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  final DateTime date;
  final Set<String> documentDates;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('temgundrap-previous-day'),
                  tooltip: context.l10n.temgundrapPreviousDay,
                  visualDensity: VisualDensity.compact,
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onPick,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        _formatDate(date),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('temgundrap-next-day'),
                  tooltip: context.l10n.temgundrapNextDay,
                  visualDensity: VisualDensity.compact,
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TemgundrapWeekStrip(
                selectedDate: date,
                documentDates: documentDates,
                onSelectDate: onSelectDate,
              ),
            ),
          ],
        ),
      );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({
    required this.section,
    required this.date,
    required this.onCreate,
    required this.onPickDate,
  });

  final _TemgundrapSection section;
  final DateTime date;
  final VoidCallback onCreate;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final isDaily = section == _TemgundrapSection.daily;
    return AppEmptyState(
      icon: isDaily ? Icons.edit_calendar_outlined : Icons.inventory_2_outlined,
      title: isDaily ? context.l10n.temgundrapNoDailyDraftTitle : context.l10n.temgundrapNoArchivedDocTitle,
      description: isDaily
          ? context.l10n.temgundrapNoDailyDraftMessage(_formatDate(date))
          : context.l10n.temgundrapNoArchivedDocMessage,
      action: FilledButton.icon(
        onPressed: isDaily ? onCreate : onPickDate,
        icon: Icon(isDaily ? Icons.add_rounded : Icons.calendar_month_outlined),
        label: Text(isDaily ? context.l10n.temgundrapNewDocButton : context.l10n.temgundrapPickDateButton),
      ),
    );
  }
}

String _formatDate(DateTime date) => DateFormat('dd MMMM yyyy', 'tr_TR').format(date);
