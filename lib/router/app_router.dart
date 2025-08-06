import 'package:go_router/go_router.dart';
import 'package:vestilo_app/modules/home/home_view.dart';
import 'package:vestilo_app/modules/offline/offline_view.dart';
import 'package:vestilo_app/modules/splash/splash_view.dart';
import '../modules/login/login_view.dart';

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', name: 'splash', builder: (context, state) => const SplashView()),
        GoRoute(path: '/offline', name: 'offline', builder: (context, state) => const OfflineView()),
        GoRoute(path: '/login', name: 'login', builder: (context, state) => const LoginView()),
        GoRoute(path: '/home', name: 'home', builder: (context, state) => const HomeView()),
      ],
      redirect: (context, state) {
        // La lógica de redirección la manejaremos en las vistas individuales
        // usando Consumer widgets de Riverpod
        return null;
      },
    );
  }
}
