import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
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
    this.embedded = false,
    super.key,
  });

  final DateTime startAt;
  final DateTime endAt;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;
  final VoidCallback? onEndPlusOneDay;
  final ValueChanged<DateTime>? onStartTimeChanged;
  final ValueChanged<DateTime>? onEndTimeChanged;
  final bool embedded;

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
          decoration: InputDecoration(hintText: l10n.temgundrapCompactTimeHint),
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
    onChanged(DateTime(current.year, current.month, current.day, parsed.hour, parsed.minute));
  }

  Widget _timeBox(
    BuildContext context, {
    required Key key,
    required Key? quickKey,
    required String label,
    required DateTime value,
    required VoidCallback onTap,
    required ValueChanged<DateTime>? onQuickChanged,
    Widget? extraAction,
  }) =>
      InkWell(
        key: key,
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.cardBorderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 11, color: context.textSecondary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      TemgundrapFormatters.militaryDateTime(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (extraAction != null) extraAction,
              if (onQuickChanged != null)
                IconButton(
                  key: quickKey,
                  tooltip: context.l10n.temgundrapCompactTimeLabel,
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  icon: const Icon(Icons.schedule_rounded),
                  onPressed: () => _promptCompactTime(context, value, onQuickChanged),
                ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final startBox = _timeBox(
      context,
      key: const Key('operation-start-time'),
      quickKey: const Key('operation-start-quick-time'),
      label: l10n.temgundrapStartTime,
      value: startAt,
      onTap: onStartTap,
      onQuickChanged: onStartTimeChanged,
    );
    final endBox = _timeBox(
      context,
      key: const Key('operation-end-time'),
      quickKey: const Key('operation-end-quick-time'),
      label: l10n.temgundrapEndTime,
      value: endAt,
      onTap: onEndTap,
      onQuickChanged: onEndTimeChanged,
      extraAction: onEndPlusOneDay == null
          ? null
          : TextButton(
              key: const Key('operation-end-plus-one-day'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 28),
              ),
              onPressed: onEndPlusOneDay,
              child: Text(l10n.temgundrapPlusOneDay, style: const TextStyle(fontSize: 11)),
            ),
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= 460
              ? Row(children: [
                  Expanded(child: startBox),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: endBox),
                ])
              : Column(children: [
                  startBox,
                  const SizedBox(height: AppSpacing.sm),
                  endBox,
                ]),
        ),
        if (onStartTimeChanged != null && onEndTimeChanged != null) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final preset in [
                  (label: '07:00–10:00', sh: 7, sm: 0, eh: 10, em: 0, addDay: 0),
                  (label: '08:00–20:00', sh: 8, sm: 0, eh: 20, em: 0, addDay: 0),
                  (label: '09:00–09:00 ${l10n.temgundrapOvernightShortTag}', sh: 9, sm: 0, eh: 9, em: 0, addDay: 1),
                  (label: '21:00–05:00 ${l10n.temgundrapOvernightShortTag}', sh: 21, sm: 0, eh: 5, em: 0, addDay: 1),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(preset.label, style: const TextStyle(fontSize: 11)),
                      onPressed: () {
                        final day = DateUtils.dateOnly(startAt);
                        onStartTimeChanged!(DateTime(day.year, day.month, day.day, preset.sh, preset.sm));
                        onEndTimeChanged!(DateTime(day.year, day.month, day.day + preset.addDay, preset.eh, preset.em));
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
    if (embedded) return content;
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: content));
  }
}
