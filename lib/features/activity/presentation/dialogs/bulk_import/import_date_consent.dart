import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';

Future<bool> confirmImportDates({
  required BuildContext context,
  required Iterable<String> dates,
  String? targetDate,
  DateTime? now,
}) async {
  final l10n = context.l10n;
  final sourceDates = dates.toSet().toList()..sort();
  final writeDates = targetDate == null ? sourceDates : [targetDate];
  final clock = now ?? DateTime.now();
  final today = DateTime(clock.year, clock.month, clock.day);
  final lastUnconfirmedDay = DateTime(clock.year, clock.month, clock.day + 3);
  final invalid = <String>[];
  final warnings = <String>[];
  for (final raw in {...sourceDates, ...writeDates}) {
    final parsed = DateTime.tryParse(raw);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw) ||
        parsed == null ||
        parsed.toIso8601String().substring(0, 10) != raw) {
      invalid.add(raw.isEmpty ? l10n.bulkImportDateUnspecified : raw);
    }
  }
  if (invalid.isEmpty) {
    for (final raw in writeDates) {
      final date = DateTime.parse(raw);
      if (date.isBefore(today)) {
        warnings.add(l10n.importDatePastWarning(_displayDay(raw)));
      } else if (date.isAfter(lastUnconfirmedDay)) {
        warnings.add(l10n.importDateFutureWarning(_displayDay(raw)));
      }
    }
  }
  final differentTarget =
      targetDate != null && sourceDates.any((date) => date != targetDate);
  if (invalid.isEmpty && warnings.isEmpty && !differentTarget) return true;
  if (!context.mounted) return false;
  final approved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(invalid.isEmpty
          ? dialogContext.l10n.importDateConfirmTitle
          : dialogContext.l10n.importDateFixTitle),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (invalid.isNotEmpty)
              Text(dialogContext.l10n
                  .importDateInvalidMessage(invalid.join(', ')))
            else ...[
              if (differentTarget) ...[
                Text(dialogContext.l10n.importDateSourceDatesLabel(
                    sourceDates.map(_displayDay).join(', '))),
                const SizedBox(height: 8),
                Text(dialogContext.l10n
                    .importDateTargetCardMessage(_displayDay(targetDate))),
                const SizedBox(height: 12),
              ],
              for (final warning in warnings)
                Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(warning)),
              Text(dialogContext.l10n.importDateWriteConfirmationNotice),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('import-date-cancel'),
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(dialogContext.l10n.commonCancel),
        ),
        if (invalid.isEmpty)
          FilledButton(
            key: const Key('import-date-approve'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.importDateApproveAndContinue),
          ),
      ],
    ),
  );
  return approved == true;
}

String _displayDay(String raw) {
  final parts = raw.split('-');
  return parts.length == 3 ? '${parts[2]}.${parts[1]}.${parts[0]}' : raw;
}
