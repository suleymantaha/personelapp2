import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/core/theme/spacing.dart';

/// Shared duty-accented card surface used across archive, batch, and combine screens.
class DutyAccentCard extends StatelessWidget {
  const DutyAccentCard({
    required this.child,
    this.dutyName,
    this.accentColor,
    this.selected = false,
    this.elevated = false,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final Widget child;
  final String? dutyName;
  final Color? accentColor;
  final bool selected;
  final bool elevated;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final stripe = accentColor ??
        (dutyName != null
            ? DutyColorPalette.colorFor(dutyName!, isDark: dark)
            : null);
    final bg = selected
        ? cs.primaryContainer.withValues(alpha: dark ? 0.55 : 0.45)
        : elevated
            ? cs.surfaceContainerHigh
            : cs.surface;
    final border = selected
        ? cs.primary
        : elevated
            ? cs.primary.withValues(alpha: 0.55)
            : cs.outlineVariant;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: border,
          width: selected || elevated ? 1.4 : 1,
        ),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: cs.primary.withValues(alpha: dark ? 0.25 : 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stripe != null)
                  Container(
                    width: 4,
                    color: stripe,
                  ),
                Expanded(
                  child: Padding(padding: padding, child: child),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill badge for team/personnel counts, statuses, and keyword tags.
class ArchiveMetricPill extends StatelessWidget {
  const ArchiveMetricPill({
    required this.label,
    this.color,
    this.icon,
    this.dotColor,
    super.key,
  });

  final String label;
  final Color? color;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = color;
    final bg = tint != null
        ? tint.withValues(alpha: dark ? 0.18 : 0.11)
        : cs.surfaceContainerHigh;
    final fg = tint ?? cs.onSurfaceVariant;
    final border = tint != null
        ? tint.withValues(alpha: dark ? 0.36 : 0.28)
        : cs.outlineVariant.withValues(alpha: 0.7);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard modal/sheet header with optional summary pill and trailing action.
class NizamSheetHeader extends StatelessWidget {
  const NizamSheetHeader({
    required this.title,
    this.subtitle,
    this.summaryPill,
    this.trailing,
    this.onClose,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? summaryPill;
  final Widget? trailing;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                ),
              ],
              if (summaryPill != null) ...[
                const SizedBox(height: 6),
                ArchiveMetricPill(label: summaryPill!, color: cs.primary),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
        if (onClose != null) ...[
          const SizedBox(width: 4),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: cs.surfaceContainerHigh,
              foregroundColor: cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Sticky bottom action bar with SafeArea, subtle top divider, and responsive width.
class NizamStickyActionBar extends StatelessWidget {
  const NizamStickyActionBar({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.readableContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
