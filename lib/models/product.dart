import 'dart:io';

enum ProductStatus { inStock, assigned, sold, returned }

extension ProductStatusExtension on ProductStatus {
  String get displayName {
    switch (this) {
      case ProductStatus.inStock:
        return 'En Stock';
      case ProductStatus.assigned:
        return 'Asignado';
      case ProductStatus.sold:
        return 'Vendido';
      case ProductStatus.returned:
        return 'Devuelto';
    }
  }

  String get value {
    switch (this) {
      case ProductStatus.inStock:
        return 'in_stock';
      case ProductStatus.assigned:
        return 'assigned';
      case ProductStatus.sold:
        return 'sold';
      case ProductStatus.returned:
        return 'returned';
    }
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
      images: images ?? this.images,
    );
  }

  factory Product.empty() {
    return Product(name: '', color: '', purchasePrice: 0.0, salePrice: 0.0, status: ProductStatus.inStock, images: []);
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
      // Note: images would need special handling for API upload
    };
  }
}
