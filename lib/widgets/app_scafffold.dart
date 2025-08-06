import 'package:flutter/material.dart';
import 'package:vestilo_app/widgets/app_text.dart';
import 'responsive.dart';

class AppScaffold extends StatelessWidget {
  final bool showAppBar;
  final String title;
  final Widget mobile;
  final Widget mobileWhenIsLoading;
  final Widget tablet;
  final Widget tabletWhenIsLoading;
  final Widget desktop;
  final Widget desktopWhenIsLoading;
  final bool isLoading;

  const AppScaffold({
    super.key,
    this.showAppBar = true,
    required this.title,
    required this.mobile,
    required this.mobileWhenIsLoading,
    required this.tablet,
    required this.tabletWhenIsLoading,
    required this.desktop,
    required this.desktopWhenIsLoading,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: AppText(title)) : null,
      body: Responsive(
        mobile: mobile,
        mobileWhenIsLoading: mobileWhenIsLoading,
        tablet: tablet,
        tabletWhenIsLoading: tabletWhenIsLoading,
        desktop: desktop,
        desktopWhenIsLoading: desktopWhenIsLoading,
        isLoading: isLoading,
      ),
    );
  }
}
