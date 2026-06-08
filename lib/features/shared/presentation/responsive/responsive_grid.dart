import 'package:flutter/material.dart';

import 'app_breakpoints.dart';

class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 260,
    this.maxColumns = 4,
    this.spacing = 12,
    this.mainAxisExtent,
    this.childAspectRatio = 1.25,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;
  final double? mainAxisExtent;
  final double childAspectRatio;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = AppBreakpoints.adaptiveColumns(
          constraints.maxWidth,
          minItemWidth: minItemWidth,
          maxColumns: maxColumns,
        );

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          itemCount: children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: mainAxisExtent,
            childAspectRatio: mainAxisExtent == null ? childAspectRatio : 1,
          ),
          itemBuilder: (_, index) => children[index],
        );
      },
    );
  }
}
