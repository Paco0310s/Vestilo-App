import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/config/app_theme.dart';
import 'package:vestilo_app/firebase_options.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/utils/app_logger.dart';
import 'services/storage_service.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize storage service
  await StorageService.init();

  // Initialize app logger
  AppLogger.initialize();
  AppLogger.info("🚀 Vestilo App Starting...");

  runApp(const ProviderScope(child: VestiloApp()));
}

class VestiloApp extends ConsumerStatefulWidget {
  const VestiloApp({super.key});

  @override
  ConsumerState<VestiloApp> createState() => _VestiloAppState();
}

class _VestiloAppState extends ConsumerState<VestiloApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  // ignore: unnecessary_overrides
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // debugPrint(state.toString());
  }

  @override
  Widget build(BuildContext context) {
    // final router = AppRouter.createRouter();

    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      // child: MaterialApp.router(title: 'Vestílo', theme: appTheme, routerConfig: router, debugShowCheckedModeBanner: false),
      child: MaterialApp(title: 'Vestílo', theme: appTheme, initialRoute: Routes.splash, routes: AppRouter().appRoutes(), debugShowCheckedModeBanner: false),
    );
  }
}
