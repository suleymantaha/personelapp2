import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

class MatrixCalendarDayTile extends StatelessWidget {
  const MatrixCalendarDayTile({
    super.key,
    required this.day,
    required this.cell,
    required this.isToday,
    required this.statusKey,
    required this.label,
    required this.semanticsLabel,
    required this.batchMode,
    required this.isSelected,
    required this.isRemoveMode,
    required this.canDrag,
    required this.onTap,
    required this.onDropFromDay,
    required this.onDragStateChanged,
  });

  final int day;
  final MatrixDayCell? cell;
  final bool isToday;
  final String statusKey;
  final String label;
  final String semanticsLabel;
  final bool batchMode;
  final bool isSelected;
  final bool isRemoveMode;
  final bool canDrag;
  final VoidCallback onTap;
  final ValueChanged<int> onDropFromDay;
  final ValueChanged<int?> onDragStateChanged;

  bool get _canSelectInRemove => cell?.hasRemovableAssignment ?? false;
  bool get _canDragCell => cell?.hasDraggableActivity ?? false;

  Widget _buildBox(
    BuildContext context, {
    bool isDropHover = false,
    double opacity = 1,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasStatus = cell != null;
    final primaryDuty = cell != null &&
            cell!.displayCode == MatrixCellCode.duty &&
            cell!.entries.isNotEmpty
        ? cell!.entries.first.duty
        : null;
    final dutyAccent = primaryDuty == null
        ? null
        : DutyColorPalette.colorFor(primaryDuty, isDark: isDark);
    final textColor = dutyAccent != null
        ? (isDark
            ? Color.lerp(dutyAccent, Colors.white, 0.35)!
            : Color.lerp(dutyAccent, Colors.black, 0.25)!)
        : context.getStatusTextColor(statusKey);
    final disabledInRemove = batchMode && isRemoveMode && !_canSelectInRemove;

    Color bg = dutyAccent != null
        ? dutyAccent.withValues(alpha: isDark ? 0.24 : 0.16)
        : (hasStatus ? context.getStatusBgColor(statusKey) : cs.surface);
    Color border = isToday
        ? (dutyAccent ?? context.cellBorderColor(isToday: true))
        : (dutyAccent != null
            ? dutyAccent.withValues(alpha: isDark ? 0.65 : 0.5)
            : context.cellBorderColor(isToday: false));
    double borderWidth = isToday ? 2 : 1;

    if (isDropHover) {
      border = context.accentOrOlive;
      borderWidth = 2.5;
      bg = context.accentSubtleBg;
    } else if (isSelected) {
      border = isRemoveMode ? cs.error : context.accentOrOlive;
      borderWidth = 2.2;
      bg = isRemoveMode
          ? cs.errorContainer
          : context.accentOrOlive.withValues(alpha: 0.22);
    }

    return Opacity(
      opacity: disabledInRemove ? 0.35 : opacity,
      child: Ink(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: borderWidth),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: hasStatus ? textColor : context.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (hasStatus)
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: 2,
                right: 2,
                child: Icon(
                  isRemoveMode ? Icons.remove_circle : Icons.check_circle,
                  size: 11,
                  color: isRemoveMode ? cs.error : context.accentOrOlive,
                ),
              )
            else if (cell?.hasConflict == true && cell!.entries.length > 1)
              Positioned(
                top: 3,
                right: 3,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: cs.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabledInRemove = batchMode && isRemoveMode && !_canSelectInRemove;

    final tile = Semantics(
      button: true,
      enabled: !disabledInRemove,
      selected: batchMode ? isSelected : null,
      label: semanticsLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: disabledInRemove ? null : onTap,
        child: _buildBox(context),
      ),
    );

    if (batchMode || !canDrag) return tile;

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != day,
      onAcceptWithDetails: (d) => onDropFromDay(d.data),
      builder: (ctx, candidate, _) {
        final hovered = candidate.isNotEmpty;
        final inner = Semantics(
          button: true,
          label: semanticsLabel,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: _buildBox(ctx, isDropHover: hovered),
          ),
        );
        if (!_canDragCell) return inner;
        return LongPressDraggable<int>(
          data: day,
          delay: const Duration(milliseconds: 260),
          onDragStarted: () {
            HapticFeedback.mediumImpact();
            onDragStateChanged(day);
          },
          onDragEnd: (_) => onDragStateChanged(null),
          onDraggableCanceled: (_, __) => onDragStateChanged(null),
          feedback: Material(
            color: Colors.transparent,
            elevation: 6,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 46,
              height: 46,
              child: _buildBox(ctx, isDropHover: true),
            ),
          ),
          childWhenDragging: _buildBox(ctx, opacity: 0.35),
          child: inner,
        );
      },
    );
  }
}
