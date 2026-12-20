import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';

class TemgundrapTimeSection extends StatelessWidget {
  const TemgundrapTimeSection({
    required this.startAt,
    required this.endAt,
    required this.onStartTap,
    required this.onEndTap,
    this.onEndPlusOneDay,
    this.onStartTimeChanged,
    this.onEndTimeChanged,
    super.key,
  });

  final DateTime startAt;
  final DateTime endAt;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;
  final VoidCallback? onEndPlusOneDay;
  final ValueChanged<DateTime>? onStartTimeChanged;
  final ValueChanged<DateTime>? onEndTimeChanged;

  Future<void> _promptCompactTime(
    BuildContext context,
    DateTime current,
    ValueChanged<DateTime> onChanged,
  ) async {
    final l10n = context.l10n;
    final initialText =
        '${current.hour.toString().padLeft(2, '0')}${current.minute.toString().padLeft(2, '0')}';
    final controller = TextEditingController(text: initialText);
    final raw = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.temgundrapCompactTimeLabel),
        content: TextField(
          key: const Key('compact-time-input'),
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.datetime,
          decoration: InputDecoration(
            hintText: l10n.temgundrapCompactTimeHint,
          ),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.temgundrapDescriptionTemplatesCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.commonApply),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty) return;
    final parsed = TemgundrapScheduleShifter.parseCompactTime(raw);
    if (parsed == null) {
      AppNotifications.warning(l10n.temgundrapCompactTimeInvalid);
      return;
    }
    onChanged(
      DateTime(
        current.year,
        current.month,
        current.day,
        parsed.hour,
        parsed.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            ListTile(
              key: const Key('operation-start-time'),
              leading: const Icon(Icons.play_circle_outline),
              title: Text(l10n.temgundrapStartTime),
              subtitle: Text(TemgundrapFormatters.militaryDateTime(startAt)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onStartTimeChanged != null)
                    IconButton(
                      key: const Key('operation-start-quick-time'),
                      tooltip: l10n.temgundrapCompactTimeLabel,
                      icon: const Icon(Icons.schedule, size: 20),
                      onPressed: () => _promptCompactTime(
                        context,
                        startAt,
                        onStartTimeChanged!,
                      ),
                    ),
                  const Icon(Icons.edit_calendar),
                ],
              ),
              onTap: onStartTap,
            ),
            ListTile(
              key: const Key('operation-end-time'),
              leading: const Icon(Icons.stop_circle_outlined),
              title: Text(l10n.temgundrapEndTime),
              subtitle: Text(TemgundrapFormatters.militaryDateTime(endAt)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEndPlusOneDay != null)
                    TextButton(
                      key: const Key('operation-end-plus-one-day'),
                      onPressed: onEndPlusOneDay,
                      child: Text(l10n.temgundrapPlusOneDay),
                    ),
                  if (onEndTimeChanged != null)
                    IconButton(
                      key: const Key('operation-end-quick-time'),
                      tooltip: l10n.temgundrapCompactTimeLabel,
                      icon: const Icon(Icons.schedule, size: 20),
                      onPressed: () => _promptCompactTime(
                        context,
                        endAt,
                        onEndTimeChanged!,
                      ),
                    ),
                  const Icon(Icons.edit_calendar),
                ],
              ),
              onTap: onEndTap,
            ),
            if (onStartTimeChanged != null && onEndTimeChanged != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final preset in const [
                      (label: '07:00–10:00', sh: 7, sm: 0, eh: 10, em: 0, addDay: 0),
                      (label: '08:00–20:00', sh: 8, sm: 0, eh: 20, em: 0, addDay: 0),
                      (label: '09:00–09:00 +1g', sh: 9, sm: 0, eh: 9, em: 0, addDay: 1),
                      (label: '21:00–05:00 +1g', sh: 21, sm: 0, eh: 5, em: 0, addDay: 1),
                    ])
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(preset.label, style: const TextStyle(fontSize: 11)),
                        onPressed: () {
                          final day = DateUtils.dateOnly(startAt);
                          onStartTimeChanged!(DateTime(day.year, day.month, day.day, preset.sh, preset.sm));
                          onEndTimeChanged!(DateTime(day.year, day.month, day.day + preset.addDay, preset.eh, preset.em));
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
