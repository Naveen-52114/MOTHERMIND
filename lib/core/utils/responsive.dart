import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isTablet(BuildContext context) => width(context) >= 600;
  static bool isLargeTablet(BuildContext context) => width(context) >= 900;
  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  static double horizontalPadding(BuildContext context) {
    final w = width(context);
    if (w >= 900) return 36;
    if (w >= 600) return 28;
    return 18;
  }

  static double maxContentWidth(BuildContext context) {
    final w = width(context);
    if (w >= 1100) return 960;
    if (w >= 600) return 720;
    return w;
  }

  static int gridColumns(BuildContext context, {int maxMobile = 1}) {
    final w = width(context);
    if (w >= 960) return 3;
    if (w >= 600) return 2;
    return maxMobile;
  }
}

/// Centers content cleanly on tablets/landscape without horizontal overflow.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),
          child: child,
        ),
      ),
    );
  }
}
