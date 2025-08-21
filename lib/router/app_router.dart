import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vestilo_app/modules/choose_role/choose_role_view.dart';
import 'package:vestilo_app/modules/home/home_view.dart';
import 'package:vestilo_app/modules/offline/offline_view.dart';
import 'package:vestilo_app/modules/add_product/add_product_view.dart';
import 'package:vestilo_app/modules/products_list/products_list_view.dart';
import 'package:vestilo_app/modules/seller_products/views/seller_products_view.dart';
import 'package:vestilo_app/modules/splash/splash_view.dart';
import 'package:vestilo_app/router/routes.dart';
import '../modules/login/login_view.dart';
import 'package:vestilo_app/modules/sales/create_sale/create_sale_view.dart';
import 'package:vestilo_app/modules/sales/summary/sale_summary_view.dart';
import 'package:vestilo_app/modules/sales/views/my_sales_view.dart';
import 'package:vestilo_app/modules/earnings/views/earnings_view.dart';
import 'package:vestilo_app/modules/profile/views/profile_view.dart';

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
        GoRoute(path: Routes.sellerProducts, name: 'seller-products', builder: (context, state) => const SellerProductsView()),
        GoRoute(path: Routes.productRegister, name: 'product-register', builder: (context, state) => const AddProductView()),
        GoRoute(path: Routes.saleCreate, name: 'sale-create', builder: (context, state) => const CreateSaleView()),
        GoRoute(path: Routes.saleSummary, name: 'sale-summary', builder: (context, state) => const SaleSummaryView()),
        GoRoute(path: Routes.mySales, name: 'my-sales', builder: (context, state) => const MySalesView()),
        GoRoute(path: Routes.earnings, name: 'earnings', builder: (context, state) => const EarningsView()),
        GoRoute(path: Routes.profile, name: 'profile', builder: (context, state) => const ProfileView()),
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
      Routes.sellerProducts: (context) => const SellerProductsView(),
      Routes.productRegister: (context) => const AddProductView(),
      Routes.saleCreate: (context) => const CreateSaleView(),
      Routes.saleSummary: (context) => const SaleSummaryView(),
      Routes.mySales: (context) => const MySalesView(),
      Routes.earnings: (context) => const EarningsView(),
      Routes.profile: (context) => const ProfileView(),
    };
  }
}
