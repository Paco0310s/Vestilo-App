import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/modules/products_list/providers/product_assignment_provider.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProductAssignmentView extends ConsumerStatefulWidget {
  final int productId;
  final String productName;

  const ProductAssignmentView({super.key, required this.productId, required this.productName});

  @override
  ConsumerState<ProductAssignmentView> createState() => _ProductAssignmentViewState();
}

class _ProductAssignmentViewState extends ConsumerState<ProductAssignmentView> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productAssignmentProvider.notifier).loadAssignmentsByProduct(widget.productId);
      ref.read(productAssignmentProvider.notifier).loadAvailableUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productAssignmentProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(title: const Text('Asignaciones'), backgroundColor: AppColors.kWarmTan, foregroundColor: Colors.white, elevation: 0),
      body: Column(
        children: [
          // Header con información del producto
          Container(
            color: AppColors.kWarmTan.withOpacity(0.1),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.inventory_2, color: AppColors.kWarmTan, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Producto:',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                      ),
                      Text(
                        widget.productName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Buscador de usuarios
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Buscar usuarios...',
                prefixIcon: Icon(Icons.search, color: AppColors.kWarmTan),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                fillColor: Colors.white,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _buildTabButton('Usuarios Asignados', Icons.people, state.assignments.length.toString(), true)),
                const SizedBox(width: 8),
                Expanded(child: _buildTabButton('Asignar Usuario', Icons.person_add, '', false)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Contenido
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : DefaultTabController(length: 2, child: TabBarView(children: [_buildAssignedUsersTab(state), _buildAvailableUsersTab(state)])),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, IconData icon, String count, bool isFirst) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.kWarmTan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.kWarmTan.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.kWarmTan, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(color: AppColors.kWarmTan, fontWeight: FontWeight.w600, fontSize: 12),
          ),
          if (count.isNotEmpty) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.kWarmTan, borderRadius: BorderRadius.circular(10)),
              child: Text(
                count,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAssignedUsersTab(ProductAssignmentState state) {
    if (state.assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No hay usuarios asignados',
              style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Asigna usuarios para que puedan vender este producto',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: state.assignments.length,
      itemBuilder: (context, index) {
        final assignment = state.assignments[index];
        final user = assignment.user;

        if (user == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.kWarmTan.withOpacity(0.2),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(color: AppColors.kWarmTan, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        if (user.email != null) ...[const SizedBox(height: 4), Text(user.email!, style: TextStyle(fontSize: 14, color: Colors.grey[600]))],
                        if (assignment.assignedAt != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Asignado: ${assignment.assignedAt!.day}/${assignment.assignedAt!.month}/${assignment.assignedAt!.year}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => _removeAssignment(assignment.id!),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvailableUsersTab(ProductAssignmentState state) {
    final assignedUserIds = state.assignments.map((a) => a.userId).toSet();
    final availableUsers = state.availableUsers
        .where((user) => !assignedUserIds.contains(user.id) && (_searchQuery.isEmpty || user.name.toLowerCase().contains(_searchQuery)))
        .toList();

    if (availableUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'No hay usuarios disponibles' : 'No se encontraron usuarios',
              style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: availableUsers.length,
      itemBuilder: (context, index) {
        final user = availableUsers[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        if (user.email != null) ...[const SizedBox(height: 4), Text(user.email!, style: TextStyle(fontSize: 14, color: Colors.grey[600]))],
                        if (user.phone != null) ...[const SizedBox(height: 4), Text(user.phone!, style: TextStyle(fontSize: 12, color: Colors.grey[500]))],
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _assignProduct(user.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Asignar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _assignProduct(int userId) async {
    final success = await ref.read(productAssignmentProvider.notifier).assignProduct(widget.productId, userId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario asignado correctamente'), backgroundColor: Colors.green));
    } else {
      final error = ref.read(productAssignmentProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Error al asignar usuario'), backgroundColor: Colors.red));
    }
  }

  Future<void> _removeAssignment(int assignmentId) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas desasignar este usuario del producto?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await ref.read(productAssignmentProvider.notifier).removeAssignment(assignmentId);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario desasignado correctamente'), backgroundColor: Colors.green));
      } else {
        final error = ref.read(productAssignmentProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Error al desasignar usuario'), backgroundColor: Colors.red));
      }
    }
  }
}
