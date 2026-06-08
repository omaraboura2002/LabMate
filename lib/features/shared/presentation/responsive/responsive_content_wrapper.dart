import 'package:flutter/material.dart';

import 'app_breakpoints.dart';

class ResponsiveContentWrapper extends StatelessWidget {
  const ResponsiveContentWrapper({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
    this.alignment = Alignment.topCenter,
    this.safeArea = false,
    this.safeAreaBottom = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;
  final AlignmentGeometry alignment;
  final bool safeArea;
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final resolvedMaxWidth =
            maxWidth ?? AppBreakpoints.maxContentWidthFor(width);
        final resolvedPadding =
            padding ?? AppBreakpoints.pagePaddingFor(context);

        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: resolvedMaxWidth),
            child: Padding(
              padding: resolvedPadding,
              child: child,
            ),
          ),
        );
      },
    );

    if (!safeArea && !safeAreaBottom) {
      return content;
    }

    return SafeArea(
      top: safeArea,
      left: safeArea,
      right: safeArea,
      bottom: safeArea || safeAreaBottom,
      child: content,
    );
  }
}
