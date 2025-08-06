import 'package:flutter/material.dart';

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget mobileWhenIsLoading;
  final Widget tablet;
  final Widget tabletWhenIsLoading;
  final Widget desktop;
  final Widget desktopWhenIsLoading;
  final bool isLoading;

  const Responsive({
    super.key,
    required this.mobile,
    required this.mobileWhenIsLoading,
    required this.tablet,
    required this.tabletWhenIsLoading,
    required this.desktop,
    required this.desktopWhenIsLoading,
    required this.isLoading,
  });

  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < 850;

  static bool isTablet(BuildContext context) => MediaQuery.of(context).size.width < 1100 && MediaQuery.of(context).size.width >= 850;

  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 1100;

  static double getWidth(BuildContext context) => MediaQuery.of(context).size.width;

  static double getHeight(BuildContext context) => MediaQuery.of(context).size.height;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      if (isDesktop(context)) {
        return desktopWhenIsLoading;
      } else if (isTablet(context)) {
        return tabletWhenIsLoading;
      } else {
        return mobileWhenIsLoading;
      }
    }

    if (isDesktop(context)) {
      return desktop;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return mobile;
    }
  }
}
