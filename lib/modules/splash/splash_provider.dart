import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/modules/login/login_service.dart';
import 'package:vestilo_app/services/connectivity_service.dart';
import 'package:vestilo_app/services/navigation_service.dart';

part 'splash_provider.g.dart';

@riverpod
Future<void> splash(Ref ref, BuildContext context) async {
  final hasInternet = await ConnectivityService.hasInternet();

  if (!hasInternet) {
    if (context.mounted) NavigationService.replaceWith(context, Routes.offline);
    return;
  }

  final bool isSignedIn = await AuthService.isSignedIn();
  final User? user = await AuthService.getUserData();

  if (!isSignedIn || user == null) {
    if (context.mounted) NavigationService.replaceWith(context, Routes.login);
    return;
  }

  if (context.mounted) NavigationService.replaceWith(context, Routes.home);
}
