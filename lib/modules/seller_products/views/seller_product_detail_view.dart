import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/functions/format_money.dart';
import 'package:vestilo_app/modules/seller_products/providers/seller_products_provider.dart';
import 'package:vestilo_app/services/seller_products_service.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class SellerProductDetailView extends ConsumerStatefulWidget {
  final int productId;
  static const String name = 'seller-product-detail';

  const SellerProductDetailView({Key? key, required this.productId}) : super(key: key);

  @override
  ConsumerState<SellerProductDetailView> createState() => _SellerProductDetailViewState();
}

class _SellerProductDetailViewState extends ConsumerState<SellerProductDetailView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sellerProductsProvider.notifier).loadProductDetails(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sellerProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalles del Producto')),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(SellerProductsState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(state.error!, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => ref.read(sellerProductsProvider.notifier).loadProductDetails(widget.productId), child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final product = state.selectedProduct;
    if (product == null) {
      return const Center(child: Text('Producto no encontrado'));
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildImageSection(product),
          _buildProductInfo(product),
          _buildPriceInfo(product),
          _buildCommissionInfo(product),
          _buildStatusInfo(product),
          _buildAssignmentInfo(product),
        ],
      ),
    );
  }

  Widget _buildImageSection(SellerProduct product) {
    return Container(
      height: 300,
      width: double.infinity,
      color: Colors.grey[100],
      child: product.imageUrl != null
          ? Image.network(
              product.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Center(child: Icon(Icons.image, size: 64, color: Colors.grey[400])),
            )
          : Center(child: Icon(Icons.image, size: 64, color: Colors.grey[400])),
    );
  }

  Widget _buildProductInfo(SellerProduct product) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Información del Producto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nombre', product.name),
            if (product.description != null) _buildInfoRow('Descripción', product.description!),
            _buildInfoRow('Color', product.color),
            if (product.size != null) _buildInfoRow('Talla', product.size!),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceInfo(SellerProduct product) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monetization_on, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Información de Precio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.kInfo.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Precio de Venta', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                      Text(
                        formatMoney(product.salePrice),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.kInfo),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionInfo(SellerProduct product) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: AppColors.kSuccess),
                const SizedBox(width: 8),
                const Text('Tu Comisión', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.kSuccess.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Porcentaje de Comisión:', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                      Text(
                        '${product.commission.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.kSuccess),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ganancia por Venta:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                      ),
                      Text(
                        formatMoney(product.commissionAmount),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.kSuccess),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Esta será tu ganancia cuando vendas este producto', style: TextStyle(fontSize: 12, color: Colors.blue[800])),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusInfo(SellerProduct product) {
    Color statusColor = _getStatusColor(product.status);
    String statusText = _getStatusText(product.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Estado del Producto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.circle, color: statusColor, size: 12),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: statusColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentInfo(SellerProduct product) {
    if (product.assignment == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assignment, color: AppColors.kWarmTan),
                const SizedBox(width: 8),
                const Text('Información de Asignación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            if (product.assignment!.assignedAt != null)
              _buildInfoRow(
                'Asignado el',
                '${product.assignment!.assignedAt!.day}/${product.assignment!.assignedAt!.month}/${product.assignment!.assignedAt!.year}',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'in_stock':
        return AppColors.kSuccess;
      case 'sold':
        return AppColors.kInfo;
      case 'reserved':
        return AppColors.kWarning;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'in_stock':
        return 'Disponible para Venta';
      case 'sold':
        return 'Vendido';
      case 'reserved':
        return 'Reservado';
      default:
        return 'Estado Desconocido';
    }
  }
}
