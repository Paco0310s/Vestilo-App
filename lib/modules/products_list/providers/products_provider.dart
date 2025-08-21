import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/services/products_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';

// Estado para los productos
class ProductsState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final Product? selectedProduct;

  ProductsState({this.products = const [], this.isLoading = false, this.error, this.selectedProduct});

  ProductsState copyWith({List<Product>? products, bool? isLoading, String? error, Product? selectedProduct}) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedProduct: selectedProduct ?? this.selectedProduct,
    );
  }
}

// Notifier para manejar los productos
class ProductsNotifier extends Notifier<ProductsState> {
  @override
  ProductsState build() {
    return ProductsState();
  }

  // Cargar todos los productos
  Future<void> loadProducts() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductsService.getProducts();

    result.when(
      (failure) {
        AppLogger.error('Error loading products: ${failure.message}');
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (products) {
        AppLogger.info('Products loaded successfully: ${products.length} products');
        state = state.copyWith(isLoading: false, products: products);
      },
    );
  }

  // Recargar productos
  Future<void> refreshProducts() async {
    await loadProducts();
  }

  // Cargar detalles de un producto específico
  Future<void> loadProductDetails(int productId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductsService.getProduct(productId);

    result.when(
      (failure) {
        AppLogger.error('Error loading product details: ${failure.message}');
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (product) {
        AppLogger.info('Product details loaded: ${product.name}');
        state = state.copyWith(isLoading: false, selectedProduct: product);
      },
    );
  }

  // Eliminar un producto
  Future<bool> deleteProduct(int productId) async {
    final result = await ProductsService.deleteProduct(productId);

    return result.when(
      (failure) {
        AppLogger.error('Error deleting product: ${failure.message}');
        state = state.copyWith(error: failure.message);
        return false;
      },
      (success) {
        AppLogger.info('Product deleted successfully');
        // Remover el producto de la lista local
        final updatedProducts = state.products.where((p) => p.id != productId).toList();
        state = state.copyWith(products: updatedProducts);
        return true;
      },
    );
  }

  // Filtrar productos por estado
  void filterByStatus(ProductStatus? status) {
    // Esta funcionalidad se puede implementar más tarde
    // Por ahora, simplemente recargar todos los productos
    loadProducts();
  }

  // Buscar productos por nombre
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return state.products;

    return state.products
        .where(
          (product) =>
              product.name.toLowerCase().contains(query.toLowerCase()) ||
              product.color.toLowerCase().contains(query.toLowerCase()) ||
              (product.description?.toLowerCase().contains(query.toLowerCase()) ?? false),
        )
        .toList();
  }

  // Limpiar el producto seleccionado
  void clearSelectedProduct() {
    state = state.copyWith(selectedProduct: null);
  }
}

// Provider principal
final productsProvider = NotifierProvider<ProductsNotifier, ProductsState>(ProductsNotifier.new);
