import 'package:flutter/material.dart';

enum ResponsiveDeviceType {
  mobile,
  tablet,
  desktop,
}

class AppBreakpoints {
  const AppBreakpoints._();

  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;

  static ResponsiveDeviceType deviceTypeOf(BuildContext context) {
    return deviceTypeFor(MediaQuery.sizeOf(context).width);
  }

  static ResponsiveDeviceType deviceTypeFor(double width) {
    if (width < mobileMaxWidth) {
      return ResponsiveDeviceType.mobile;
    }
    if (width <= tabletMaxWidth) {
      return ResponsiveDeviceType.tablet;
    }
    return ResponsiveDeviceType.desktop;
  }

  static bool isMobile(BuildContext context) {
    return deviceTypeOf(context) == ResponsiveDeviceType.mobile;
  }

  static bool isTablet(BuildContext context) {
    return deviceTypeOf(context) == ResponsiveDeviceType.tablet;
  }

  static bool isDesktop(BuildContext context) {
    return deviceTypeOf(context) == ResponsiveDeviceType.desktop;
  }

  static double maxContentWidthFor(
    double width, {
    double tabletMaxContentWidth = 920,
    double desktopMaxContentWidth = 1220,
  }) {
    final deviceType = deviceTypeFor(width);
    switch (deviceType) {
      case ResponsiveDeviceType.mobile:
        return width;
      case ResponsiveDeviceType.tablet:
        return tabletMaxContentWidth;
      case ResponsiveDeviceType.desktop:
        return desktopMaxContentWidth;
    }
  }

  static double horizontalPaddingFor(double width) {
    final deviceType = deviceTypeFor(width);
    switch (deviceType) {
      case ResponsiveDeviceType.mobile:
        return 16;
      case ResponsiveDeviceType.tablet:
        return 24;
      case ResponsiveDeviceType.desktop:
        return 32;
    }
  }

  static EdgeInsets pagePaddingFor(
    BuildContext context, {
    double top = 16,
    double bottom = 24,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = horizontalPaddingFor(width);
    return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
  }

  static int adaptiveColumns(
    double width, {
    required double minItemWidth,
    int maxColumns = 4,
  }) {
    if (width <= 0) {
      return 1;
    }
    final count = (width / minItemWidth).floor();
    return count.clamp(1, maxColumns);
  }
}
