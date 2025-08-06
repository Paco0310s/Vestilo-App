import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/config/app_assets.dart';
import 'package:vestilo_app/modules/splash/splash_provider.dart';
import 'package:vestilo_app/widgets/app_loading_widget.dart';

class SplashView extends ConsumerWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(splashProvider(context));
    });

    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: double.infinity, height: 200, child: Image.asset(AppAssets.logoTransparent)),
          const SizedBox(height: 16),
          const AppLoadingWidget(),
        ],
      ),
    );
  }
}
