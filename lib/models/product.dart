import 'dart:io';

enum ProductStatus { IN_STOCK, ASSIGNED, SOLD, RETURNED }

enum PaymentMethod { CASH, TRANSFER, CARD }

extension ProductStatusExtension on ProductStatus {
  String get displayName {
    switch (this) {
      case ProductStatus.IN_STOCK:
        return 'En Stock';
      case ProductStatus.ASSIGNED:
        return 'Asignado';
      case ProductStatus.SOLD:
        return 'Vendido';
      case ProductStatus.RETURNED:
        return 'Devuelto';
    }
  }

  String get value {
    return name;
  }
}

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.CASH:
        return 'Efectivo';
      case PaymentMethod.TRANSFER:
        return 'Transferencia';
      case PaymentMethod.CARD:
        return 'Tarjeta';
    }
  }

  String get value {
    return name;
  }
}

class Product {
  final int? id;
  final String name;
  final String? description;
  final String color;
  final String? size;
  final double purchasePrice;
  final double salePrice;
  final ProductStatus status;
  final PaymentMethod paymethod;
  final List<File> images;

  Product({
    this.id,
    required this.name,
    this.description,
    required this.color,
    this.size,
    required this.purchasePrice,
    required this.salePrice,
    required this.status,
    required this.paymethod,
    required this.images,
  });

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? color,
    String? size,
    double? purchasePrice,
    double? salePrice,
    ProductStatus? status,
    PaymentMethod? paymethod,
    List<File>? images,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      size: size ?? this.size,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      status: status ?? this.status,
      paymethod: paymethod ?? this.paymethod,
      images: images ?? this.images,
    );
  }

  factory Product.empty() {
    return Product(name: '', color: '', purchasePrice: 0.0, salePrice: 0.0, status: ProductStatus.IN_STOCK, paymethod: PaymentMethod.CASH, images: []);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
      'size': size,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'status': status.value,
      'paymethod': paymethod.value,
      // Note: images would need special handling for API upload
    };
  }
}
