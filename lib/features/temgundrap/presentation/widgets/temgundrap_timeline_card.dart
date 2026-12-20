import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapTimelineCard extends StatelessWidget {
  const TemgundrapTimelineCard({
    required this.operations,
    required this.conflictMap,
    this.onTapOperation,
    super.key,
  });

  final List<TemgundrapOperation> operations;
  final Map<int, List<TemgundrapConflict>> conflictMap;
  final ValueChanged<int>? onTapOperation;

  static ({double leftFactor, double widthFactor, bool overnight}) spanFor(
    TemgundrapOperation op,
  ) {
    final startMinutes = (op.startAt.hour * 60 + op.startAt.minute).clamp(0, 1439);
    final startDay = DateUtils.dateOnly(op.startAt);
    final endDay = DateUtils.dateOnly(op.endAt);
    final overnight = endDay.isAfter(startDay);
    final rawEndMinutes = overnight ? 1440 : op.endAt.hour * 60 + op.endAt.minute;
    final endMinutes = rawEndMinutes <= startMinutes
        ? (startMinutes + 60).clamp(60, 1440)
        : rawEndMinutes.clamp(0, 1440);
    return (
      leftFactor: startMinutes / 1440.0,
      widthFactor: ((endMinutes - startMinutes) / 1440.0).clamp(0.08, 1.0),
      overnight: overnight,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (operations.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final totalConflicts = conflictMap.length;

    return Card(
      key: const Key('temgundrap-timeline-card'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.timeline_rounded, size: 18, color: context.accentOrOlive),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.temgundrapTimelineTitle,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
                if (totalConflicts > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.warningColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: context.warningColor),
                    ),
                    child: Text(
                      l10n.temgundrapConflictChipShort(totalConflicts),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.warningColor,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(flex: 3, child: SizedBox.shrink()),
                const SizedBox(width: 8),
                Expanded(
                  flex: 7,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final h in const ['00', '06', '12', '18', '24'])
                        Text(
                          h,
                          style: TextStyle(
                            fontSize: 10,
                            color: context.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < operations.length; i++)
              _TimelineBarRow(
                index: i,
                operation: operations[i],
                hasConflict: (conflictMap[i] ?? const []).isNotEmpty,
                onTap: onTapOperation == null ? null : () => onTapOperation!(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineBarRow extends StatelessWidget {
  const _TimelineBarRow({
    required this.index,
    required this.operation,
    required this.hasConflict,
    this.onTap,
  });

  final int index;
  final TemgundrapOperation operation;
  final bool hasConflict;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final span = TemgundrapTimelineCard.spanFor(operation);
    final barColor = hasConflict ? context.warningColor : context.accentOrOlive;
    final startLabel =
        '${operation.startAt.hour.toString().padLeft(2, '0')}:${operation.startAt.minute.toString().padLeft(2, '0')}';
    final endLabel = span.overnight
        ? context.l10n.temgundrapOvernightShortTag
        : '${operation.endAt.hour.toString().padLeft(2, '0')}:${operation.endAt.minute.toString().padLeft(2, '0')}';
    final areaLine = operation.operationArea.split('\n').first.trim();

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                '${index + 1}. ${areaLine.isEmpty ? operation.purpose : areaLine}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 7,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final left = (span.leftFactor * width).clamp(0.0, width);
                  final barWidth = (span.widthFactor * width).clamp(24.0, width - left);
                  return Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: left,
                          width: barWidth,
                          top: 1,
                          bottom: 1,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '$startLabel–$endLabel',
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: context.onAccentOrOlive,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
