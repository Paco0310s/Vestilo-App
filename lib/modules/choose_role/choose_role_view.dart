import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/config/app_assets.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
import 'package:vestilo_app/widgets/app_button.dart';

class ChooseRoleView extends ConsumerWidget {
  const ChooseRoleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String rolesString = StorageService.getString(AppConfig.rolesKey) ?? '';
    List<String> roles = rolesString.split(',');

    return Scaffold(
      appBar: AppBar(title: Text('Seleccionar Rol')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.asset(AppAssets.logoTransparent, width: MediaQuery.of(context).size.width, height: 200, fit: BoxFit.cover),
            Expanded(
              child: ListView.separated(
                itemCount: roles.length,
                itemBuilder: (context, index) {
                  final role = roles[index];
                  return AppButton(
                    text: role,
                    onPressed: () {
                      StorageService.setString(AppConfig.currentRoleKey, role);
                      NavigationService.replaceWith(context, Routes.home);
                    },
                  );
                },
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 15);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
