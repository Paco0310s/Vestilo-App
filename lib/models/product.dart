import 'dart:io';
import 'package:vestilo_app/config/app_config.dart';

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
  final List<File> images; // Para imágenes locales (al crear)
  final List<String> imageUrls; // Para URLs de imágenes del servidor

  Product({
    this.id,
    required this.name,
    this.description,
    required this.color,
    this.size,
    required this.purchasePrice,
    required this.salePrice,
    required this.status,
    this.images = const [],
    this.imageUrls = const [],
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
    List<String>? imageUrls,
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
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }

  factory Product.empty() {
    return Product(name: '', color: '', purchasePrice: 0.0, salePrice: 0.0, status: ProductStatus.inStock, images: [], imageUrls: []);
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    // Helper para parsear double de forma segura
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper para parsear el status
    ProductStatus parseStatus(String? status) {
      switch (status) {
        case 'in_stock':
          return ProductStatus.inStock;
        case 'assigned':
          return ProductStatus.assigned;
        case 'sold':
          return ProductStatus.sold;
        case 'returned':
          return ProductStatus.returned;
        default:
          return ProductStatus.inStock;
      }
    }

    // Helper para extraer URLs de imágenes
    List<String> parseImageUrls(dynamic images) {
      if (images is List) {
        return images
            .map((img) {
              if (img is Map<String, dynamic> && img['file'] != null) {
                return img['file']['path'] as String? ?? '';
              } else if (img is Map<String, dynamic> && img['path'] != null) {
                return img['path'] as String;
              }
              return '';
            })
            .where((url) => url.isNotEmpty)
            .toList();
      }
      return [];
    }

    return Product(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      color: json['color'] as String? ?? '',
      size: json['size'] as String?,
      purchasePrice: parseDouble(json['purchase_price']),
      salePrice: parseDouble(json['sale_price']),
      status: parseStatus(json['status'] as String?),
      images: const [], // No se usan en la respuesta del servidor
      imageUrls: parseImageUrls(json['images']),
    );
  }

  // Método para obtener la primera imagen disponible
  String? get firstImageUrl {
    if (imageUrls.isNotEmpty) {
      String path = imageUrls.first;
      // Remover diagonal inicial si existe para evitar duplicación
      if (path.startsWith('/')) {
        path = path.substring(1);
      }
      return '${AppConfig.baseServerUrl}/$path';
    }
    return null;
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
