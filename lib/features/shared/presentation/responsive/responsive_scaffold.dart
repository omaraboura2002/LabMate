import 'package:flutter/material.dart';

import 'responsive_content_wrapper.dart';

class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.wrapBody = true,
    this.bodyPadding,
    this.maxBodyWidth,
    this.safeAreaBody = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool wrapBody;
  final EdgeInsetsGeometry? bodyPadding;
  final double? maxBodyWidth;
  final bool safeAreaBody;

  @override
  Widget build(BuildContext context) {
    final effectiveBody = wrapBody
        ? ResponsiveContentWrapper(
            padding: bodyPadding,
            maxWidth: maxBodyWidth,
            safeArea: safeAreaBody,
            child: body,
          )
        : safeAreaBody
            ? SafeArea(child: body)
            : body;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      body: effectiveBody,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
