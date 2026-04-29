import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  RESPONSIVE LAYOUT SYSTEM
//  Breakpoints: Mobile < 600 | Tablet 600–1023 | Desktop ≥ 1024
// ═══════════════════════════════════════════════════════════════════════════════

/// Breakpoint constants
class AppBreakpoints {
  static const double mobile = 600;
  static const double tablet = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobile;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= mobile && w < tablet;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tablet;

  static ScreenSize of(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < mobile) return ScreenSize.mobile;
    if (w < tablet) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }
}

enum ScreenSize { mobile, tablet, desktop }

/// Main responsive layout switcher — renders mobile / tablet / desktop
/// depending on current breakpoint.
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget tablet;
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (w < AppBreakpoints.mobile) return mobile;
        if (w < AppBreakpoints.tablet) return tablet;
        return desktop;
      },
    );
  }
}

/// Convenience builder version — gives the builder a [ScreenSize] enum.
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenSize size, BoxConstraints constraints) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final size = AppBreakpoints.of(ctx);
        return builder(ctx, size, constraints);
      },
    );
  }
}

/// Helper to pick a value depending on current screen size.
T responsiveValue<T>(
  BuildContext context, {
  required T mobile,
  required T tablet,
  required T desktop,
}) {
  switch (AppBreakpoints.of(context)) {
    case ScreenSize.mobile:
      return mobile;
    case ScreenSize.tablet:
      return tablet;
    case ScreenSize.desktop:
      return desktop;
  }
}

/// Responsive padding helper.
EdgeInsets responsivePadding(BuildContext context) {
  return responsiveValue(
    context,
    mobile: const EdgeInsets.all(16),
    tablet: const EdgeInsets.all(24),
    desktop: const EdgeInsets.all(32),
  );
}

/// Responsive grid column count.
int responsiveGridColumns(BuildContext context, {int mobile = 1, int tablet = 2, int desktop = 4}) {
  return responsiveValue(
    context,
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  );
}
