import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/services/dio_service.dart';

// Modelo para productos del vendedor con información de comisión
class SellerProduct {
  final int id;
  final String name;
  final String? description;
  final String color;
  final String? size;
  final double salePrice;
  final String status;
  final String? imageUrl;
  final double commission;
  final double commissionAmount;
  final ProductAssignmentInfo? assignment;

  SellerProduct({
    required this.id,
    required this.name,
    this.description,
    required this.color,
    this.size,
    required this.salePrice,
    required this.status,
    this.imageUrl,
    required this.commission,
    required this.commissionAmount,
    this.assignment,
  });

  factory SellerProduct.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    final double salePrice = parseDouble(json['sale_price']);
    final double commission = parseDouble(json['commission'] ?? json['user_commission'] ?? 0.0);
    final double commissionAmount = salePrice * (commission / 100);

    // Usar image_url del backend si está disponible, sino construir manualmente
    String? imageUrl = json['image_url'] as String?;

    // Fallback: construir URL de imagen si no viene del backend
    if (imageUrl == null && json['images'] != null && json['images'].isNotEmpty) {
      final String imagePath = json['images'][0]['file']?['path'] ?? '';
      if (imagePath.isNotEmpty) {
        // Remover diagonal inicial si existe para evitar doble diagonal
        final cleanPath = imagePath.startsWith('/') ? imagePath.substring(1) : imagePath;
        imageUrl = '${AppConfig.baseServerUrl}/$cleanPath';
      }
    }

    return SellerProduct(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      color: json['color'] as String? ?? '',
      size: json['size'] as String?,
      salePrice: salePrice,
      status: json['status'] as String? ?? 'in_stock',
      imageUrl: imageUrl,
      commission: commission,
      commissionAmount: commissionAmount,
      assignment: json['product_assignment'] != null ? ProductAssignmentInfo.fromJson(json['product_assignment'] as Map<String, dynamic>) : null,
    );
  }
}

class ProductAssignmentInfo {
  final int id;
  final DateTime? assignedAt;

  ProductAssignmentInfo({required this.id, this.assignedAt});

  factory ProductAssignmentInfo.fromJson(Map<String, dynamic> json) {
    return ProductAssignmentInfo(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      assignedAt: json['assigned_at'] != null ? DateTime.parse(json['assigned_at'] as String) : null,
    );
  }
}

class SellerProductsService {
  // Obtener productos asignados al vendedor actual
  static Future<Either<HttpFailure, List<SellerProduct>>> getMyProducts() async {
    return await DioService.getArray<List<SellerProduct>>(
      '/product-assignments/my-products',
      (data) => data.map((item) => SellerProduct.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  // Obtener detalles de un producto específico para el vendedor
  static Future<Either<HttpFailure, SellerProduct>> getProductDetails(int productId) async {
    return await DioService.get<SellerProduct>('/product-assignments/my-products/$productId', (data) => SellerProduct.fromJson(data));
  }

  // Buscar productos asignados
  static Future<Either<HttpFailure, List<SellerProduct>>> searchMyProducts(String query) async {
    return await DioService.getArray<List<SellerProduct>>(
      '/product-assignments/my-products?search=$query',
      (data) => data.map((item) => SellerProduct.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}
