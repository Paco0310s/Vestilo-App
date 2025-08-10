import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/modules/login/login_service.dart';
import 'package:vestilo_app/services/connectivity_service.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';

part 'splash_provider.g.dart';

@riverpod
Future<void> splash(Ref ref, BuildContext context) async {
  final hasInternet = await ConnectivityService.hasInternet();

  if (!hasInternet) {
    if (context.mounted) NavigationService.replaceWith(context, Routes.offline);
    return;
  }

  final bool isSignedIn = await AuthService.isSignedIn();

  if (!isSignedIn) {
    if (context.mounted) NavigationService.replaceWith(context, Routes.login);
    return;
  }

  final Either<HttpFailure, User> userDataResponse = await AuthService.getUserData();

  userDataResponse.when(
    (failure) {
      SnackbarUtil.showError(context, failure.message);
      if (context.mounted) NavigationService.replaceWith(context, Routes.login);
    },
    (success) {
      if (context.mounted) NavigationService.replaceWith(context, Routes.home);
    },
  );
}
