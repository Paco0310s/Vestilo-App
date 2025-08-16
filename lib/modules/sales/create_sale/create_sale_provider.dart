import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/modules/sales/sale_models.dart';
import 'package:vestilo_app/services/product_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';
import 'package:vestilo_app/services/storage_service.dart';

// Provider para lista de productos asignados
final assignedProductsProvider = FutureProvider<List<Product>>((ref) async {
  AppLogger.info('🔍 Solicitando productos asignados al usuario...');

  // Verificar autenticación básica
  final token = StorageService.getString('token');
  if (token == null) {
    AppLogger.error('❌ No hay token almacenado - usuario no autenticado');
    return [];
  }

  // Usar el nuevo endpoint que filtra por asignaciones
  final result = await ProductService.getAssignedProducts(limit: 100);
  return result.when(
    (failure) {
      AppLogger.error('❌ Error obteniendo productos asignados: ${failure.message}');
      return [];
    },
    (products) {
      AppLogger.info('✅ ${products.length} productos asignados obtenidos');
      return products;
    },
  );
});

// Estado del formulario de creación de venta
class CreateSaleFormState {
  final int? productId;
  final Product? selectedProduct;
  final double? manualPrice;
  final double discountPercent;
  final String? error;

  const CreateSaleFormState({this.productId, this.selectedProduct, this.manualPrice, this.discountPercent = 0, this.error});

  double? get basePrice => selectedProduct?.salePrice;

  double? get computedFinalPrice {
    if (basePrice == null) return null;
    if (manualPrice != null) return manualPrice;
    return basePrice! * (1 - discountPercent / 100);
  }

  bool get isValid => productId != null && computedFinalPrice != null;

  CreateSaleFormState copyWith({
    int? productId,
    Product? selectedProduct,
    double? manualPrice,
    double? discountPercent,
    String? error,
    bool clearManualPrice = false,
  }) {
    return CreateSaleFormState(
      productId: productId ?? this.productId,
      selectedProduct: selectedProduct ?? this.selectedProduct,
      manualPrice: clearManualPrice ? null : (manualPrice ?? this.manualPrice),
      discountPercent: discountPercent ?? this.discountPercent,
      error: error,
    );
  }
}

class CreateSaleFormNotifier extends Notifier<CreateSaleFormState> {
  @override
  CreateSaleFormState build() => const CreateSaleFormState();

  void setProduct(Product product) {
    state = state.copyWith(productId: product.id, selectedProduct: product, clearManualPrice: true, discountPercent: 0);
  }

  void setProductIdManual(int id) {
    state = state.copyWith(productId: id, selectedProduct: null, clearManualPrice: true, discountPercent: 0);
  }

  void setManualPrice(double? price) {
    state = state.copyWith(manualPrice: price, discountPercent: 0);
  }

  void setDiscountPercent(double percent) {
    state = state.copyWith(discountPercent: percent, clearManualPrice: true);
  }
}

final createSaleFormProvider = NotifierProvider<CreateSaleFormNotifier, CreateSaleFormState>(() => CreateSaleFormNotifier());

// Provider para el borrador de venta (lista de items)
class SaleDraftNotifier extends Notifier<SaleDraft> {
  @override
  SaleDraft build() => const SaleDraft();

  void addFromForm(CreateSaleFormState form) {
    if (!form.isValid || form.productId == null || form.computedFinalPrice == null) return;

    // Obtener porcentaje de comisión desde storage
    double commissionPercent = 0;
    final roleJson = StorageService.getJson('currentRole');
    if (roleJson != null) {
      final dynamic cp = roleJson['commission_percent'];
      if (cp is num) commissionPercent = cp.toDouble();
    } else {
      final cpStr = StorageService.getString('commissionPercent');
      if (cpStr != null) {
        commissionPercent = double.tryParse(cpStr) ?? 0;
      }
    }

    if (commissionPercent.isNaN || commissionPercent < 0) commissionPercent = 0;

    final finalPrice = form.computedFinalPrice!;
    final originalPrice = form.basePrice ?? finalPrice;
    final discountPercent = originalPrice == 0 ? 0.0 : 100.0 * (1 - (finalPrice / originalPrice));

    final item = SaleItem(
      productId: form.productId!,
      productName: form.selectedProduct?.name ?? 'Producto ${form.productId}',
      originalPrice: originalPrice,
      finalPrice: finalPrice,
      discountPercent: discountPercent,
      commissionPercent: commissionPercent,
      commissionAmount: finalPrice * commissionPercent,
    );

    state = state.addItem(item);
  }

  void removeAt(int index) => state = state.removeAt(index);
  void clear() => state = state.clear();

  void setPaymentMethod(PaymentMethod method) => state = state.setPaymentMethod(method);
}

final saleDraftProvider = NotifierProvider<SaleDraftNotifier, SaleDraft>(() => SaleDraftNotifier());
