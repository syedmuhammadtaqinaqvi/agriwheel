import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Centers content and caps width for phones/tablets. Use [safeTop] when there is no shell app bar.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.padding,
    this.safeTop = false,
    this.safeBottom = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool safeTop;
  final bool safeBottom;

  static double maxContentWidthFor(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 900) return 840;
    if (w >= 600) return 600;
    return 480;
  }

  static double horizontalInset(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 600) return 24;
    return AppSpacing.margin;
  }

  @override
  Widget build(BuildContext context) {
    final inset = horizontalInset(context);
    final resolvedPadding = padding ?? EdgeInsets.symmetric(horizontal: inset);

    return SafeArea(
      top: safeTop,
      bottom: safeBottom,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidthFor(context)),
          child: Padding(padding: resolvedPadding, child: child),
        ),
      ),
    );
  }
}