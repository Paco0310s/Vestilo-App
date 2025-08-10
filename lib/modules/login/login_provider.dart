import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/modules/login/login_service.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';

part 'login_provider.g.dart';

@riverpod
Future<void> login(Ref ref, BuildContext context, String emailOrPhone, String password) async {
  // ref.read(loginLoadingProvider.notifier).isLoading();
  final Either<HttpFailure, User> userDataResponse = await AuthService.login(emailOrPhone, password);
  // ref.read(loginLoadingProvider.notifier).isNotLoading();

  userDataResponse.when(
    (failure) {
      SnackbarUtil.showError(context, failure.message);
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

@riverpod
class LoginLoading extends _$LoginLoading {
  @override
  bool build() => false;

  void isLoading() {
    state = true;
  }

  void isNotLoading() {
    state = false;
  }
}
