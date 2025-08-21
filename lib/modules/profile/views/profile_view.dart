import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/roles.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProfileView extends ConsumerWidget {
  static const String name = 'profile';

  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? userName = StorageService.getString(AppConfig.userNameKey);
    final String? email = StorageService.getString(AppConfig.emailKey);
    final String? phone = StorageService.getString(AppConfig.phoneKey);
    final String? role = StorageService.getString(AppConfig.currentRoleKey);
    final UserRole userRole = getUserRole(role);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil'), backgroundColor: AppColors.kWarmTan.withOpacity(0.1)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card de información personal
            _buildPersonalInfoCard(userName, email, phone, userRole),
            const SizedBox(height: 16),

            // Card de estadísticas rápidas (solo para vendedor)
            if (userRole == UserRole.seller) ...[_buildQuickStatsCard(context), const SizedBox(height: 16)],

            // Card de acciones
            _buildActionsCard(context, userRole),
            const SizedBox(height: 16),

            // Card de configuración
            _buildSettingsCard(context),
            const SizedBox(height: 32),

            // Botón de cambiar rol (si tiene múltiples roles)
            _buildChangeRoleButton(context),

            // Botón de cerrar sesión
            _buildLogoutButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard(String? userName, String? email, String? phone, UserRole userRole) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.kWarmTan.withOpacity(0.2),
                  child: Icon(Icons.person, size: 35, color: AppColors.kWarmTan),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName ?? 'Usuario', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: _getRoleColor(userRole).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          _getRoleText(userRole),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _getRoleColor(userRole)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(Icons.email, 'Correo', email ?? 'No disponible'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.phone, 'Teléfono', phone ?? 'No disponible'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickStatsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Acceso Rápido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    'Mis Ventas',
                    Icons.history,
                    AppColors.kInfo,
                    () => NavigationService.navigateTo(context, Routes.mySales),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    'Ganancias',
                    Icons.bar_chart,
                    AppColors.kSuccess,
                    () => NavigationService.navigateTo(context, Routes.earnings),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, UserRole userRole) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.apps, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Acciones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            if (userRole == UserRole.seller || userRole == UserRole.admin) ...[
              _buildActionTile(
                'Nueva Venta',
                'Registrar una nueva venta',
                Icons.add_shopping_cart,
                () => NavigationService.navigateTo(context, Routes.saleCreate),
              ),
            ],
            if (userRole == UserRole.seller) ...[
              _buildActionTile(
                'Mis Productos',
                'Ver productos asignados y comisiones',
                Icons.inventory_2,
                () => NavigationService.navigateTo(context, Routes.sellerProducts),
              ),
            ],
            if (userRole == UserRole.admin) ...[
              _buildActionTile(
                'Gestionar Productos',
                'Ver y administrar productos',
                Icons.inventory,
                () => NavigationService.navigateTo(context, Routes.productsList),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Configuración', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildActionTile('Acerca de la App', 'Información y versión', Icons.info_outline, () => _showAboutDialog(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.kWarmTan.withOpacity(0.1),
        child: Icon(icon, color: AppColors.kWarmTan, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildChangeRoleButton(BuildContext context) {
    // Obtener todos los roles del usuario
    final String? rolesString = StorageService.getString(AppConfig.rolesKey);
    if (rolesString == null) return const SizedBox.shrink();

    // Parsear los roles (asumiendo que están separados por comas)
    final List<String> userRoles = rolesString.split(',').map((e) => e.trim()).toList();

    // Solo mostrar el botón si tiene más de un rol
    if (userRoles.length <= 1) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => NavigationService.replaceUntil(context, Routes.chooseRole),
          icon: Icon(Icons.swap_horiz, color: AppColors.kWarmTan),
          label: Text(
            'Cambiar Rol',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.kWarmTan),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            side: BorderSide(color: AppColors.kWarmTan, width: 2),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout, color: Colors.white),
        label: const Text(
          'Cerrar Sesión',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.kError,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return AppColors.kError;
      case UserRole.seller:
        return AppColors.kSuccess;
      case UserRole.client:
        return AppColors.kInfo;
      default:
        return Colors.grey;
    }
  }

  String _getRoleText(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.seller:
        return 'Vendedor';
      case UserRole.client:
        return 'Cliente';
      default:
        return 'Usuario';
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acerca de Vestilo'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aplicación de gestión de ventas'),
            SizedBox(height: 8),
            Text('Versión: 1.0.0'),
            SizedBox(height: 8),
            Text('Desarrollado con Flutter'),
            Text('Por Paco Sotelo'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar'))],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _logout(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.kError),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  // void _showChangeRoleDialog(BuildContext context, List<String> userRoles) {
  //   final String? currentRole = StorageService.getString(AppConfig.currentRoleKey);

  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Cambiar Rol'),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Text('Selecciona el rol que deseas usar:'),
  //           const SizedBox(height: 16),
  //           ...userRoles.map((role) {
  //             final UserRole userRole = getUserRole(role);
  //             final bool isCurrentRole = role == currentRole;

  //             return Container(
  //               margin: const EdgeInsets.only(bottom: 8),
  //               child: InkWell(
  //                 onTap: isCurrentRole
  //                     ? null
  //                     : () {
  //                         Navigator.of(context).pop();
  //                         _changeRole(context, role);
  //                       },
  //                 child: Container(
  //                   padding: const EdgeInsets.all(16),
  //                   decoration: BoxDecoration(
  //                     color: isCurrentRole ? _getRoleColor(userRole).withOpacity(0.2) : Colors.grey.withOpacity(0.1),
  //                     borderRadius: BorderRadius.circular(12),
  //                     border: Border.all(color: isCurrentRole ? _getRoleColor(userRole) : Colors.grey.withOpacity(0.3), width: isCurrentRole ? 2 : 1),
  //                   ),
  //                   child: Row(
  //                     children: [
  //                       Icon(isCurrentRole ? Icons.check_circle : Icons.radio_button_unchecked, color: isCurrentRole ? _getRoleColor(userRole) : Colors.grey),
  //                       const SizedBox(width: 12),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Text(
  //                               _getRoleText(userRole),
  //                               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isCurrentRole ? _getRoleColor(userRole) : Colors.black87),
  //                             ),
  //                             if (isCurrentRole) Text('Rol actual', style: TextStyle(fontSize: 12, color: _getRoleColor(userRole))),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             );
  //           }).toList(),
  //         ],
  //       ),
  //       actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar'))],
  //     ),
  //   );
  // }

  // void _changeRole(BuildContext context, String newRole) {
  //   // Guardar el nuevo rol
  //   StorageService.setString(AppConfig.currentRoleKey, newRole);

  //   // Mostrar mensaje de confirmación
  //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rol cambiado a ${_getRoleText(getUserRole(newRole))}'), backgroundColor: Colors.green));

  //   // Navegar a la vista de selección de rol para que se recargue la interfaz
  //   Navigator.of(context).pushNamedAndRemoveUntil(Routes.chooseRole, (route) => false);
  // }

  void _logout(BuildContext context) {
    // Limpiar el storage
    StorageService.remove(AppConfig.tokenKey);
    StorageService.remove(AppConfig.userNameKey);
    StorageService.remove(AppConfig.emailKey);
    StorageService.remove(AppConfig.phoneKey);
    StorageService.remove(AppConfig.userIdKey);
    StorageService.remove(AppConfig.rolesKey);
    StorageService.remove(AppConfig.currentRoleKey);

    // Navegar al login y limpiar el stack
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }
}
