import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';

export 'app_state_views.dart';

/// Standartlaştırılmış uygulama kartı bileşeni.
///
/// Kart tıklaması ([onTap]) ile sağ üst köşe veya kenar aksiyonları
/// ([trailingAction]) arasındaki dokunma olaylarını izole eder.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.trailingAction,
    this.margin,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.borderColor,
    this.backgroundColor,
    this.borderRadius,
    this.elevation = 0,
    this.clipBehavior = Clip.antiAlias,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? trailingAction;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final double elevation;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppSpacing.cardRadius);
    final effectiveBorder = borderColor ?? context.cardBorderColor;
    final effectiveBg = backgroundColor ?? context.colorScheme.surface;

    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: AppSpacing.cardGap),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: Border.all(color: effectiveBorder),
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: VisualPalette.black.withValues(
                    alpha: context.isDarkMode ? 0.35 : 0.05,
                  ),
                  blurRadius: elevation * 2,
                  offset: Offset(0, elevation),
                ),
              ]
            : null,
      ),
      clipBehavior: clipBehavior,
      child: Stack(
        children: [
          Material(
            color: VisualPalette.transparent,
            child: onTap != null || onLongPress != null
                ? InkWell(
                    borderRadius: effectiveRadius,
                    onTap: onTap,
                    onLongPress: onLongPress,
                    child: Padding(padding: padding, child: child),
                  )
                : Padding(padding: padding, child: child),
          ),
          if (trailingAction != null)
            Positioned(
              top: 4,
              right: 4,
              child: trailingAction!,
            ),
        ],
      ),
    );
  }
}
