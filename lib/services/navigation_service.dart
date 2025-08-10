import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

class NavigationService {
  static Future<void> navigateTo(BuildContext context, String route) async {
    if (context.mounted) {
      Navigator.of(context).pushNamed(route);
      // context.go(route);
    }
  }

  static Future<void> replaceWith(BuildContext context, String route) async {
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed(route);
      // context.go(route);
    }
  }
}
