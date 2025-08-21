import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/functions/format_money.dart';
import 'package:vestilo_app/modules/seller_products/providers/seller_products_provider.dart';
import 'package:vestilo_app/modules/seller_products/views/seller_product_detail_view.dart';
import 'package:vestilo_app/services/seller_products_service.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class SellerProductsView extends ConsumerStatefulWidget {
  static const String name = 'seller-products';

  const SellerProductsView({Key? key}) : super(key: key);

  @override
  ConsumerState<SellerProductsView> createState() => _SellerProductsViewState();
}

class _SellerProductsViewState extends ConsumerState<SellerProductsView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sellerProductsProvider.notifier).loadMyProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sellerProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Productos')),
      body: Column(
        children: [
          // Header con estadísticas rápidas
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: _buildQuickStat('Total', state.products.length.toString(), Icons.inventory_2, AppColors.kWarmTan)),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickStat(
                    'Disponibles',
                    state.products.where((p) => p.status == 'in_stock').length.toString(),
                    Icons.check_circle,
                    AppColors.kSuccess,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickStat('Vendidos', state.products.where((p) => p.status == 'sold').length.toString(), Icons.shopping_cart, AppColors.kInfo),
                ),
              ],
            ),
          ),

          // Buscador y filtros
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Campo de búsqueda
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    if (value.isEmpty) {
                      ref.read(sellerProductsProvider.notifier).loadMyProducts();
                    }
                  },
                  onSubmitted: (value) {
                    ref.read(sellerProductsProvider.notifier).searchProducts(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar productos...',
                    prefixIcon: Icon(Icons.search, color: AppColors.kWarmTan),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(sellerProductsProvider.notifier).loadMyProducts();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    fillColor: Colors.white,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // Filtros de estado
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildStatusFilter('all', 'Todos'),
                      _buildStatusFilter('in_stock', 'Disponibles'),
                      _buildStatusFilter('sold', 'Vendidos'),
                      _buildStatusFilter('reserved', 'Reservados'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Lista de productos
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(state.error!, style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: () => ref.read(sellerProductsProvider.notifier).loadMyProducts(), child: const Text('Reintentar')),
                      ],
                    ),
                  )
                : _buildProductsList(state),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(String status, String label) {
    final bool isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedStatus = status;
          });
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.kWarmTan.withOpacity(0.2),
        checkmarkColor: AppColors.kWarmTan,
        labelStyle: TextStyle(color: isSelected ? AppColors.kWarmTan : Colors.grey[600], fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
        side: BorderSide(color: isSelected ? AppColors.kWarmTan : Colors.grey.withOpacity(0.3)),
      ),
    );
  }

  Widget _buildProductsList(SellerProductsState state) {
    final filteredProducts = _selectedStatus == 'all' ? state.products : state.products.where((product) => product.status == _selectedStatus).toList();

    if (filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty ? 'No se encontraron productos' : 'No tienes productos asignados',
              style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty ? 'Intenta con otros términos de búsqueda' : 'Los productos asignados aparecerán aquí',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final product = filteredProducts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _navigateToProductDetail(product),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Imagen del producto
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                      child: product.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Icon(Icons.image, color: Colors.grey[400]),
                              ),
                            )
                          : Icon(Icons.image, color: Colors.grey[400], size: 30),
                    ),
                    const SizedBox(width: 16),

                    // Información del producto
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text('Color: ${product.color}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                              if (product.size != null) ...[
                                const SizedBox(width: 8),
                                Text('• Talla: ${product.size}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text('Precio: ${formatMoney(product.salePrice)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.kSuccess.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                child: Text(
                                  'Ganancia: ${formatMoney(product.commissionAmount)}',
                                  style: TextStyle(fontSize: 12, color: AppColors.kSuccess, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Estado del producto
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: _getStatusColor(product.status).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        _getStatusText(product.status),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _getStatusColor(product.status)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
        return 'Disponible';
      case 'sold':
        return 'Vendido';
      case 'reserved':
        return 'Reservado';
      default:
        return 'Desconocido';
    }
  }

  void _navigateToProductDetail(SellerProduct product) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => SellerProductDetailView(productId: product.id)));
  }
}
