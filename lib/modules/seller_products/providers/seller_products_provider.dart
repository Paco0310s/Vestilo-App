import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/services/seller_products_service.dart';

class SellerProductsState {
  final List<SellerProduct> products;
  final SellerProduct? selectedProduct;
  final bool isLoading;
  final String? error;

  SellerProductsState({this.products = const [], this.selectedProduct, this.isLoading = false, this.error});

  SellerProductsState copyWith({List<SellerProduct>? products, SellerProduct? selectedProduct, bool? isLoading, String? error}) {
    return SellerProductsState(
      products: products ?? this.products,
      selectedProduct: selectedProduct ?? this.selectedProduct,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SellerProductsNotifier extends Notifier<SellerProductsState> {
  @override
  SellerProductsState build() {
    return SellerProductsState();
  }

  Future<void> loadMyProducts() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await SellerProductsService.getMyProducts();

    result.when(
      (error) => state = state.copyWith(isLoading: false, error: error.message),
      (products) => state = state.copyWith(isLoading: false, products: products),
    );
  }

  Future<void> loadProductDetails(int productId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await SellerProductsService.getProductDetails(productId);

    result.when(
      (error) => state = state.copyWith(isLoading: false, error: error.message),
      (product) => state = state.copyWith(isLoading: false, selectedProduct: product),
    );
  }

  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      await loadMyProducts();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    final result = await SellerProductsService.searchMyProducts(query);

    result.when(
      (error) => state = state.copyWith(isLoading: false, error: error.message),
      (products) => state = state.copyWith(isLoading: false, products: products),
    );
  }

  void clearSelectedProduct() {
    state = state.copyWith(selectedProduct: null);
  }
}

final sellerProductsProvider = NotifierProvider<SellerProductsNotifier, SellerProductsState>(() {
  return SellerProductsNotifier();
});
