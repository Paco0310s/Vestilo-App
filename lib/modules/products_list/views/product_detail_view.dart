import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/functions/format_money.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/modules/products_list/providers/products_provider.dart';
import 'package:vestilo_app/modules/products_list/views/product_assignment_view.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProductDetailView extends ConsumerStatefulWidget {
  final int productId;
  static const String name = 'product-detail';

  const ProductDetailView({Key? key, required this.productId}) : super(key: key);

  @override
  ConsumerState<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends ConsumerState<ProductDetailView> {
  @override
  void initState() {
    super.initState();
    // Cargar detalles del producto
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productsProvider.notifier).loadProductDetails(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del Producto'),
        actions: [
          if (productsState.selectedProduct != null) ...[
            IconButton(icon: const Icon(Icons.edit), onPressed: () => _showEditDialog(productsState.selectedProduct!)),
            IconButton(icon: const Icon(Icons.delete), onPressed: () => _showDeleteDialog(productsState.selectedProduct!)),
          ],
        ],
      ),
      body: _buildBody(productsState),
    );
  }

  Widget _buildBody(ProductsState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Error al cargar el producto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => ref.read(productsProvider.notifier).loadProductDetails(widget.productId), child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final product = state.selectedProduct;
    if (product == null) {
      return const Center(child: Text('Producto no encontrado'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen del producto
          _buildProductImage(product),
          const SizedBox(height: 20),

          // Información básica
          _buildBasicInfo(product),
          const SizedBox(height: 16),

          // Información de precios
          _buildPriceInfo(product),
          const SizedBox(height: 16),

          // Estado del producto
          _buildStatusInfo(product),
          const SizedBox(height: 16),

          // Información adicional
          if (product.description != null && product.description!.isNotEmpty) ...[_buildDescriptionCard(product), const SizedBox(height: 16)],

          // Acciones
          _buildActionsCard(product),
        ],
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        height: 250,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey.shade100),
        child: product.firstImageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(product.firstImageUrl!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage()),
              )
            : _buildPlaceholderImage(),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey.shade100),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              'Sin imagen',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo(Product product) {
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
                Icon(Icons.info, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Información General', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nombre', product.name),
            const SizedBox(height: 12),
            _buildInfoRow('Color', product.color),
            if (product.size != null && product.size!.isNotEmpty) ...[const SizedBox(height: 12), _buildInfoRow('Talla', product.size!)],
          ],
        ),
      ),
    );
  }

  Widget _buildPriceInfo(Product product) {
    final profit = product.salePrice - product.purchasePrice;
    final profitPercentage = product.purchasePrice > 0 ? (profit / product.purchasePrice * 100) : 0;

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
                Icon(Icons.attach_money, color: AppColors.kSuccess),
                const SizedBox(width: 8),
                const Text('Información Financiera', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('Precio Compra', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(product.purchasePrice),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.kError),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text('Precio Venta', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(product.salePrice),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.kSuccess),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: profit >= 0 ? AppColors.kSuccess.withOpacity(0.1) : AppColors.kError.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: profit >= 0 ? AppColors.kSuccess.withOpacity(0.3) : AppColors.kError.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ganancia', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      Text(
                        formatMoney(profit),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: profit >= 0 ? AppColors.kSuccess : AppColors.kError),
                      ),
                    ],
                  ),
                  Text(
                    '${profitPercentage.toStringAsFixed(1)}%',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: profit >= 0 ? AppColors.kSuccess : AppColors.kError),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusInfo(Product product) {
    Color statusColor;
    IconData statusIcon;

    switch (product.status) {
      case ProductStatus.inStock:
        statusColor = AppColors.kSuccess;
        statusIcon = Icons.check_circle;
        break;
      case ProductStatus.assigned:
        statusColor = AppColors.kWarning;
        statusIcon = Icons.person;
        break;
      case ProductStatus.sold:
        statusColor = AppColors.kInfo;
        statusIcon = Icons.shopping_cart;
        break;
      case ProductStatus.returned:
        statusColor = AppColors.kError;
        statusIcon = Icons.keyboard_return;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(50)),
              child: Icon(statusIcon, color: statusColor, size: 24),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estado del Producto', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(
                  product.status.displayName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard(Product product) {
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
                Icon(Icons.description, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Descripción', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(product.description!, style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(Product product) {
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
                const Text('Acciones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showEditDialog(product),
                    icon: const Icon(Icons.edit, size: 20),
                    label: const Text('Editar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kInfo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showDeleteDialog(product),
                    icon: const Icon(Icons.delete, size: 20),
                    label: const Text('Eliminar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kError,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToProductAssignment(product),
                icon: const Icon(Icons.person_add, size: 20),
                label: const Text('Asignar a Vendedores'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.kWarmTan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ),
        const Text(': ', style: TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  void _showEditDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Producto'),
        content: const Text('Funcionalidad de edición próximamente disponible.'),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar'))],
      ),
    );
  }

  void _showDeleteDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Producto'),
        content: Text('¿Estás seguro de que quieres eliminar "${product.name}"?\n\nEsta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await ref.read(productsProvider.notifier).deleteProduct(product.id!);
              if (success && mounted) {
                Navigator.of(context).pop(); // Volver a la lista
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Producto "${product.name}" eliminado exitosamente')));
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.kError),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _navigateToProductAssignment(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductAssignmentView(productId: product.id!, productName: product.name),
      ),
    );
  }
}
