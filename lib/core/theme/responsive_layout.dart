import 'package:material_ui/material_ui.dart';

/// Screen Breakpoints for the application
class AppBreakpoints {
  static const double mobile = 600;
  static const double tablet = 1024;
}

/// Helper extension on [BuildContext] for responsive layout checks and values
extension ResponsiveContext on BuildContext {
  /// Screen width
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Screen height
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// True if current screen is mobile (< 600px)
  bool get isMobile => screenWidth < AppBreakpoints.mobile;

  /// True if current screen is tablet (600px - 1024px)
  bool get isTablet =>
      screenWidth >= AppBreakpoints.mobile &&
      screenWidth < AppBreakpoints.tablet;

  /// True if current screen is desktop/wide (>= 1024px)
  bool get isDesktop => screenWidth >= AppBreakpoints.tablet;

  /// Return value based on current breakpoint
  T responsiveValue<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop) {
      return desktop ?? tablet ?? mobile;
    }
    if (isTablet) {
      return tablet ?? mobile;
    }
    return mobile;
  }
}

/// A wrapper widget that centers content and limits max width on desktop/tablet views
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    required this.child,
    super.key,
    this.maxWidth = 1200,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
