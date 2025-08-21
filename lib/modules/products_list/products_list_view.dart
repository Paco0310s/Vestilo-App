import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/functions/format_money.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/modules/products_list/providers/products_provider.dart';
import 'package:vestilo_app/modules/products_list/views/product_detail_view.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProductsListView extends ConsumerStatefulWidget {
  const ProductsListView({super.key});

  @override
  ConsumerState<ProductsListView> createState() => _ProductsListViewState();
}

class _ProductsListViewState extends ConsumerState<ProductsListView> {
  final TextEditingController _searchController = TextEditingController();
  ProductStatus? _selectedStatus;
  List<Product> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    // Cargar productos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productsProvider.notifier).loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);

    // Actualizar productos filtrados cuando cambie el estado
    _updateFilteredProducts(productsState.products);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Productos'),
        backgroundColor: AppColors.kWarmTan.withOpacity(0.1),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(productsProvider.notifier).refreshProducts())],
      ),
      body: Column(
        children: [
          // Filtros y búsqueda
          _buildFiltersSection(),

          // Lista de productos
          Expanded(child: _buildProductsList(productsState)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NavigationService.replaceWith(context, Routes.productRegister),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Producto'),
        backgroundColor: AppColors.kWarmTan,
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          // Barra de búsqueda
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar productos...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.kWarmTan),
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),

          // Filtro por estado
          Row(
            children: [
              const Text('Estado: ', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildStatusChip('Todos', null),
                      const SizedBox(width: 8),
                      _buildStatusChip('En Stock', ProductStatus.inStock),
                      const SizedBox(width: 8),
                      _buildStatusChip('Asignado', ProductStatus.assigned),
                      const SizedBox(width: 8),
                      _buildStatusChip('Vendido', ProductStatus.sold),
                      const SizedBox(width: 8),
                      _buildStatusChip('Devuelto', ProductStatus.returned),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, ProductStatus? status) {
    final isSelected = _selectedStatus == status;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: AppColors.kWarmTan.withOpacity(0.2),
      checkmarkColor: AppColors.kWarmTan,
      labelStyle: TextStyle(color: isSelected ? AppColors.kWarmTan : Colors.grey.shade700, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
    );
  }

  Widget _buildProductsList(ProductsState state) {
    if (state.isLoading && state.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Error al cargar productos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => ref.read(productsProvider.notifier).refreshProducts(), child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (_filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No se encontraron productos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              'Intenta ajustar los filtros o agregar nuevos productos',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(productsProvider.notifier).refreshProducts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    Color statusColor = _getStatusColor(product.status);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToProductDetail(product),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Imagen del producto
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey.shade100),
                child: product.firstImageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(product.firstImageUrl!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => _buildPlaceholderIcon()),
                      )
                    : _buildPlaceholderIcon(),
              ),
              const SizedBox(width: 16),

              // Información del producto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            product.status.displayName,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Color: ${product.color}${product.size != null ? ' • Talla: ${product.size}' : ''}',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Compra', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            Text(
                              formatMoney(product.purchasePrice),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kError),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Venta', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            Text(
                              formatMoney(product.salePrice),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kSuccess),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Ganancia', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            Text(
                              formatMoney(product.salePrice - product.purchasePrice),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: product.salePrice > product.purchasePrice ? AppColors.kSuccess : AppColors.kError,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Icono de flecha
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey.shade100),
      child: Center(child: Icon(Icons.inventory_2_outlined, size: 32, color: Colors.grey.shade400)),
    );
  }

  Color _getStatusColor(ProductStatus status) {
    switch (status) {
      case ProductStatus.inStock:
        return AppColors.kSuccess;
      case ProductStatus.assigned:
        return AppColors.kWarning;
      case ProductStatus.sold:
        return AppColors.kInfo;
      case ProductStatus.returned:
        return AppColors.kError;
    }
  }

  void _updateFilteredProducts(List<Product> products) {
    List<Product> filtered = products;

    // Filtrar por texto de búsqueda
    final searchQuery = _searchController.text.toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (product) =>
                product.name.toLowerCase().contains(searchQuery) ||
                product.color.toLowerCase().contains(searchQuery) ||
                (product.description?.toLowerCase().contains(searchQuery) ?? false),
          )
          .toList();
    }

    // Filtrar por estado
    if (_selectedStatus != null) {
      filtered = filtered.where((product) => product.status == _selectedStatus).toList();
    }

    _filteredProducts = filtered;
  }

  void _navigateToProductDetail(Product product) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProductDetailView(productId: product.id!)));
  }
}
