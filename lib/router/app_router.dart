import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vestilo_app/modules/choose_role/choose_role_view.dart';
import 'package:vestilo_app/modules/home/home_view.dart';
import 'package:vestilo_app/modules/offline/offline_view.dart';
import 'package:vestilo_app/modules/product_register/product_register_view.dart';
import 'package:vestilo_app/modules/products_list/products_list_view.dart';
import 'package:vestilo_app/modules/splash/splash_view.dart';
import 'package:vestilo_app/router/routes.dart';
import '../modules/login/login_view.dart';

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: Routes.splash,
      routes: [
        GoRoute(path: Routes.splash, name: 'splash', builder: (context, state) => const SplashView()),
        GoRoute(path: Routes.offline, name: 'offline', builder: (context, state) => const OfflineView()),
        GoRoute(path: Routes.login, name: 'login', builder: (context, state) => const LoginView()),
        GoRoute(path: Routes.home, name: 'home', builder: (context, state) => const HomeView()),
        GoRoute(path: Routes.chooseRole, name: 'choose-role', builder: (context, state) => const ChooseRoleView()),
        GoRoute(path: Routes.productsList, name: 'products-list', builder: (context, state) => const ProductsListView()),
        GoRoute(path: Routes.productRegister, name: 'product-register', builder: (context, state) => const ProductRegisterView()),
      ],
      redirect: (context, state) {
        // La lógica de redirección la manejaremos en las vistas individuales
        // usando Consumer widgets de Riverpod
        return null;
      },
    );
  }

  Map<String, Widget Function(BuildContext)> appRoutes() {
    return {
      Routes.splash: (context) => const SplashView(),
      Routes.login: (context) => const LoginView(),
      Routes.home: (context) => const HomeView(),
      Routes.offline: (context) => const OfflineView(),
      Routes.chooseRole: (context) => const ChooseRoleView(),
      Routes.productsList: (context) => const ProductsListView(),
      Routes.productRegister: (context) => const ProductRegisterView(),
    };
  }
}
