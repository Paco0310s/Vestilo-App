import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/modules/login/login_service.dart';
import 'package:vestilo_app/services/connectivity_service.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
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
    (user) {
      // Save user data to storage
      StorageService.setInt(AppConfig.userIdKey, user.id);
      StorageService.setString(AppConfig.userNameKey, user.name);
      StorageService.setString(AppConfig.emailKey, user.email);
      StorageService.setString(AppConfig.phoneKey, user.phone);
      StorageService.setString(AppConfig.tokenKey, user.token);
      StorageService.setString(AppConfig.rolesKey, user.roles.join(','));

      if (user.roles.length > 1) {
        // Navigate to the choose role screen
        SnackbarUtil.showSuccess(context, 'Bienvenido ${user.name}');
        NavigationService.replaceWith(context, Routes.chooseRole);
      } else if (user.roles.length == 1) {
        // Navigate to the home screen
        StorageService.setString(AppConfig.currentRoleKey, user.roles.first);
        SnackbarUtil.showSuccess(context, 'Bienvenido ${user.name}');
        NavigationService.replaceWith(context, Routes.home);
      } else {
        SnackbarUtil.showError(context, 'No tienes roles asignados, por favor contacta al administrador.');
      }
    },
  );
}
