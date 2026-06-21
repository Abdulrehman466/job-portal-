import 'package:flutter/material.dart';

/// Breakpoints used to build a single responsive UI that adapts across
/// mobile, tablet, and desktop/web without duplicating screens.
class Responsive {
  Responsive._();

  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  static bool isMobile(BuildContext context) => MediaQuery.sizeOf(context).width < mobileMax;
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobileMax && w < tabletMax;
  }
  static bool isDesktop(BuildContext context) => MediaQuery.sizeOf(context).width >= tabletMax;

  /// Number of grid columns for job listing grids depending on screen size.
  static int gridColumns(BuildContext context) {
    if (isDesktop(context)) return 3;
    if (isTablet(context)) return 2;
    return 1;
  }

  /// Caps content width on large screens so text/cards don't stretch edge to edge.
  static double contentMaxWidth(BuildContext context) {
    if (isDesktop(context)) return 1100;
    if (isTablet(context)) return 760;
    return double.infinity;
  }
}

/// Convenience widget that centers and width-constrains its child on
/// large screens, while behaving like a plain container on mobile.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  const ResponsiveCenter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
        child: child,
      ),
    );
  }
}
