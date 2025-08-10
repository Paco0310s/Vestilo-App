import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/modules/login/login_service.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';

part 'login_provider.g.dart';

@riverpod
Future<void> login(Ref ref, BuildContext context, String emailOrPhone, String password) async {
  ref.read(loginLoadingProvider.notifier).showLoading();
  final Either<HttpFailure, User> userDataResponse = await AuthService.login(emailOrPhone, password);
  ref.read(loginLoadingProvider.notifier).hideLoading();

  userDataResponse.when(
    (failure) {
      SnackbarUtil.showError(context, failure.message);
    },
    (user) {
      SnackbarUtil.showSuccess(context, 'Bienvenido ${user.name}');
      // Navigate to the home screen
      NavigationService.replaceWith(context, Routes.home);
    },
  );
}

@riverpod
class LoginLoading extends _$LoginLoading {
  @override
  bool build() => false;

  void showLoading() {
    state = true;
  }

  void hideLoading() {
    state = false;
  }
}
