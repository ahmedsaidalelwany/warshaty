import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Responsive {
  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 600;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.orientationOf(context) == Orientation.landscape;
  }

  static double screenWidth(BuildContext context) {
    return MediaQuery.sizeOf(context).width;
  }

  static double screenHeight(BuildContext context) {
    return MediaQuery.sizeOf(context).height;
  }

  static double _responsiveValue(
    BuildContext context, {
    required double minValue,
    required double maxValue,
    double minSize = 320,
    double maxSize = 1400,
  }) {
    final size = MediaQuery.sizeOf(context).shortestSide;
    final clampedSize = size.clamp(minSize, maxSize);
    final ratio = (clampedSize - minSize) / (maxSize - minSize);
    return minValue + (maxValue - minValue) * ratio;
  }

  /// Calculates responsive padding based on ScreenUtil
  static EdgeInsets pagePadding(BuildContext context) {
    final padding = _responsiveValue(context, minValue: 16.w, maxValue: 32.w);
    return EdgeInsets.all(padding);
  }

  /// Responsive grid columns count
  static int gridCrossAxisCount(
    BuildContext context, {
    int phone = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    final size = MediaQuery.sizeOf(context).shortestSide.clamp(320, 1400);

    if (size <= 600) {
      final ratio = (size - 320) / (600 - 320);
      final count = (phone + (tablet - phone) * ratio).round();
      return count.clamp(phone, tablet);
    }

    final ratio = (size - 600) / (1400 - 600);
    final count = (tablet + (desktop - tablet) * ratio).round();
    return count.clamp(tablet, desktop);
  }

  /// Proportional font sizing via ScreenUtil
  static double font(BuildContext context, double baseSize) {
    final scale = _responsiveValue(context, minValue: 0.9, maxValue: 1.1);
    return (baseSize * scale).sp;
  }

  /// One UI rounded corner radius scale
  static double cardRadius(BuildContext context) {
    return _responsiveValue(context, minValue: 20.r, maxValue: 24.r);
  }
}
