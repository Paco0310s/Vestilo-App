import 'package:flutter/foundation.dart';

/// Métodos de pago soportados (aplican a toda la venta en este escenario)
enum PaymentMethod { cash, card, transfer }

extension PaymentMethodX on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.card:
        return 'Tarjeta';
      case PaymentMethod.transfer:
        return 'Transferencia';
    }
  }

  String get value {
    switch (this) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.transfer:
        return 'transfer';
    }
  }
}

class SaleItem {
  final int productId;
  final String productName; // para mostrar en UI
  final double originalPrice; // precio sugerido / normal
  final double finalPrice; // precio aplicado (descuento manual o porcentaje)
  final double discountPercent; // 0..100 (calculado)
  final double commissionPercent; // porcentaje aplicado sobre finalPrice
  final double commissionAmount; // finalPrice * commissionPercent

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.originalPrice,
    required this.finalPrice,
    required this.discountPercent,
    required this.commissionPercent,
    required this.commissionAmount,
  });

  double get discountAmount => originalPrice - finalPrice;

  SaleItem copyWith({
    int? productId,
    String? productName,
    double? originalPrice,
    double? finalPrice,
    double? discountPercent,
    double? commissionPercent,
    double? commissionAmount,
  }) => SaleItem(
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    originalPrice: originalPrice ?? this.originalPrice,
    finalPrice: finalPrice ?? this.finalPrice,
    discountPercent: discountPercent ?? this.discountPercent,
    commissionPercent: commissionPercent ?? this.commissionPercent,
    commissionAmount: commissionAmount ?? this.commissionAmount,
  );
}

@immutable
class SaleDraft {
  final List<SaleItem> items;
  final PaymentMethod paymentMethod;
  const SaleDraft({this.items = const [], this.paymentMethod = PaymentMethod.cash});

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.originalPrice);
  double get total => items.fold(0.0, (sum, i) => sum + i.finalPrice);
  double get totalDiscount => subtotal - total;
  double get totalCommission => items.fold(0.0, (sum, i) => sum + i.commissionAmount);
  bool get isEmpty => items.isEmpty;

  SaleDraft addItem(SaleItem item) => SaleDraft(items: [...items, item], paymentMethod: paymentMethod);
  SaleDraft removeAt(int index) {
    final copy = [...items];
    copy.removeAt(index);
    return SaleDraft(items: copy, paymentMethod: paymentMethod);
  }

  SaleDraft replaceAt(int index, SaleItem item) {
    final copy = [...items];
    copy[index] = item;
    return SaleDraft(items: copy, paymentMethod: paymentMethod);
  }

  SaleDraft clear() => SaleDraft(items: const [], paymentMethod: paymentMethod);

  SaleDraft setPaymentMethod(PaymentMethod method) => SaleDraft(items: items, paymentMethod: method);
}
