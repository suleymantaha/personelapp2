import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_hub_widgets.dart';

enum TemgundrapSection { daily, archive }

String formatTemgundrapLongDate(DateTime date) =>
    DateFormat.localeExists('tr_TR')
        ? DateFormat('dd MMMM yyyy', 'tr_TR').format(date)
        : DateFormat('dd.MM.yyyy').format(date);

class TemgundrapSectionSwitcher extends StatelessWidget {
  const TemgundrapSectionSwitcher({
    required this.section,
    required this.draftCount,
    required this.archiveCount,
    required this.onChanged,
    super.key,
  });

  final TemgundrapSection section;
  final int draftCount;
  final int archiveCount;
  final ValueChanged<TemgundrapSection> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<TemgundrapSection>(
        segments: [
          ButtonSegment(
            value: TemgundrapSection.daily,
            icon: const Icon(Icons.edit_calendar_outlined, size: 18),
            label: Text(
              context.l10n.temgundrapDailyWithCount(draftCount),
              key: const Key('temgundrap-daily-tab'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ButtonSegment(
            value: TemgundrapSection.archive,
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

class TemgundrapCompactDateHeader extends StatelessWidget {
  const TemgundrapCompactDateHeader({
    required this.date,
    required this.documentDates,
    required this.onSelectDate,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
    super.key,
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
                        formatTemgundrapLongDate(date),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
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

class TemgundrapEmptySection extends StatelessWidget {
  const TemgundrapEmptySection({
    required this.section,
    required this.date,
    required this.onCreate,
    required this.onPickDate,
    super.key,
  });

  final TemgundrapSection section;
  final DateTime date;
  final VoidCallback onCreate;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final isDaily = section == TemgundrapSection.daily;
    return AppEmptyState(
      icon: isDaily ? Icons.edit_calendar_outlined : Icons.inventory_2_outlined,
      title: isDaily
          ? context.l10n.temgundrapNoDailyDraftTitle
          : context.l10n.temgundrapNoArchivedDocTitle,
      description: isDaily
          ? context.l10n
              .temgundrapNoDailyDraftMessage(formatTemgundrapLongDate(date))
          : context.l10n.temgundrapNoArchivedDocMessage,
      action: FilledButton.icon(
        onPressed: isDaily ? onCreate : onPickDate,
        icon: Icon(
            isDaily ? Icons.add_rounded : Icons.calendar_month_outlined),
        label: Text(isDaily
            ? context.l10n.temgundrapNewDocButton
            : context.l10n.temgundrapPickDateButton),
      ),
    );
  }
}
