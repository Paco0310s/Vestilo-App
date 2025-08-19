import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:vestilo_app/config/app_assets.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/roles.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
import 'package:vestilo_app/widgets/app_colors.dart';
import 'package:vestilo_app/widgets/app_text.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? role = StorageService.getString(AppConfig.currentRoleKey);
    final UserRole userRole = getUserRole(role);

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),
      floatingActionButton: (userRole == UserRole.admin || userRole == UserRole.seller)
          ? _NewSaleFab(onTap: () => NavigationService.navigateTo(context, Routes.saleCreate))
          : null,
      body: Builder(
        builder: (context) {
          switch (userRole) {
            case UserRole.admin:
              return AdministrationView();
            case UserRole.seller:
              return SellerView();
            case UserRole.client:
              return ClientView();
            default:
              return const Center(child: Text('Rol no reconocido'));
          }
        },
      ),
    );
  }
}

class AdministrationView extends StatelessWidget {
  const AdministrationView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.asset(AppAssets.logoTransparent, width: MediaQuery.of(context).size.width, height: 200, fit: BoxFit.cover),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(15),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _ItemView('Productos', Icons.production_quantity_limits, () {
                NavigationService.navigateTo(context, Routes.productsList);
              }),
              _ItemView('Ventas', Icons.sell, () {
                NavigationService.navigateTo(context, Routes.saleCreate);
              }),
              _ItemView('Mis Ventas', Icons.history, () {
                NavigationService.navigateTo(context, Routes.mySales);
              }),
              _ItemView('Ganancias', Icons.bar_chart, () {
                NavigationService.navigateTo(context, Routes.earnings);
              }),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemView extends StatelessWidget {
  const _ItemView(this.title, this.icon, this.onTap);

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon), Gap(15), AppText(title)]),
        ),
      ),
    );
  }
}

class SellerView extends StatelessWidget {
  const SellerView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.asset(AppAssets.logoTransparent, width: MediaQuery.of(context).size.width, height: 200, fit: BoxFit.cover),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(15),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _ItemView('Mis Ventas', Icons.history, () {
                NavigationService.navigateTo(context, Routes.mySales);
              }),
              _ItemView('Nueva Venta', Icons.add_shopping_cart, () {
                NavigationService.navigateTo(context, Routes.saleCreate);
              }),
              _ItemView('Ganancias', Icons.bar_chart, () {
                NavigationService.navigateTo(context, Routes.earnings);
              }),
              _ItemView('Perfil', Icons.person, () {
                NavigationService.navigateTo(context, Routes.profile);
              }),
            ],
          ),
        ],
      ),
    );
  }
}

class ClientView extends StatelessWidget {
  const ClientView({super.key});

  @override
  Widget build(BuildContext context) {
    final String? name = StorageService.getString(AppConfig.userNameKey);
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.asset(AppAssets.logoTransparent, width: MediaQuery.of(context).size.width, height: 200, fit: BoxFit.cover),
          AppText('Hola, ¡$name!', fontWeight: FontWeight.bold, fontSize: 22),
          const SizedBox(height: 10),
          AppText('Bienvenido a la aplicación de cliente.', fontWeight: FontWeight.normal, fontSize: 16),
          const SizedBox(height: 40),
          AppText('Próximamente', fontWeight: FontWeight.normal, fontSize: 40),
        ],
      ),
    );
  }
}

class _NewSaleFab extends StatelessWidget {
  final VoidCallback onTap;
  const _NewSaleFab({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onTap,
      icon: const Icon(Icons.point_of_sale),
      label: const Text('Nueva Venta'),
      backgroundColor: AppColors.kWarmTan,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
