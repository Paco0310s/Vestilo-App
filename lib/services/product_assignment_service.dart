import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/services/dio_service.dart';

// Modelo para asignación de productos
class ProductAssignment {
  final int? id;
  final int productId;
  final int userId;
  final DateTime? assignedAt;
  final DateTime? createdAt;
  final ProductAssignmentProduct? product;
  final ProductAssignmentUser? user;

  ProductAssignment({this.id, required this.productId, required this.userId, this.assignedAt, this.createdAt, this.product, this.user});

  factory ProductAssignment.fromJson(Map<String, dynamic> json) {
    return ProductAssignment(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      productId: json['product_id'] is int ? json['product_id'] as int : int.tryParse(json['product_id'].toString()) ?? 0,
      userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse(json['user_id'].toString()) ?? 0,
      assignedAt: json['assigned_at'] != null ? DateTime.parse(json['assigned_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      product: json['product'] != null ? ProductAssignmentProduct.fromJson(json['product'] as Map<String, dynamic>) : null,
      user: json['user'] != null ? ProductAssignmentUser.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'product_id': productId, 'user_id': userId};
  }
}

class ProductAssignmentProduct {
  final int id;
  final String name;
  final String color;
  final String? size;
  final double salePrice;
  final String status;

  ProductAssignmentProduct({required this.id, required this.name, required this.color, this.size, required this.salePrice, required this.status});

  factory ProductAssignmentProduct.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return ProductAssignmentProduct(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? '',
      color: json['color'] as String? ?? '',
      size: json['size'] as String?,
      salePrice: parseDouble(json['sale_price']),
      status: json['status'] as String? ?? 'in_stock',
    );
  }
}

class ProductAssignmentUser {
  final int id;
  final String name;
  final String? email;

  ProductAssignmentUser({required this.id, required this.name, this.email});

  factory ProductAssignmentUser.fromJson(Map<String, dynamic> json) {
    return ProductAssignmentUser(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
    );
  }
}

// Modelo para usuarios disponibles
class AvailableUser {
  final int id;
  final String name;
  final String? email;
  final String? phone;

  AvailableUser({required this.id, required this.name, this.email, this.phone});

  factory AvailableUser.fromJson(Map<String, dynamic> json) {
    return AvailableUser(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
    );
  }
}

class ProductAssignmentService {
  // Obtener todas las asignaciones
  static Future<Either<HttpFailure, List<ProductAssignment>>> getProductAssignments() async {
    return await DioService.getArray<List<ProductAssignment>>(
      '/product-assignments',
      (data) => data.map((item) => ProductAssignment.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  // Obtener asignaciones de un producto específico
  static Future<Either<HttpFailure, List<ProductAssignment>>> getProductAssignmentsByProduct(int productId) async {
    return await DioService.getArray<List<ProductAssignment>>(
      '/product-assignments?product_id=$productId',
      (data) => data.map((item) => ProductAssignment.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  // Obtener asignaciones de un usuario específico
  static Future<Either<HttpFailure, List<ProductAssignment>>> getProductAssignmentsByUser(int userId) async {
    return await DioService.getArray<List<ProductAssignment>>(
      '/product-assignments?user_id=$userId',
      (data) => data.map((item) => ProductAssignment.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  // Crear una nueva asignación
  static Future<Either<HttpFailure, ProductAssignment>> createProductAssignment(int productId, int userId) async {
    return await DioService.post<ProductAssignment>('/product-assignments', {
      'product_id': productId,
      'user_id': userId,
    }, (data) => ProductAssignment.fromJson(data));
  }

  // Eliminar una asignación
  static Future<Either<HttpFailure, bool>> deleteProductAssignment(int assignmentId) async {
    return await DioService.delete('/product-assignments/$assignmentId');
  }

  // Obtener usuarios disponibles (vendedores)
  static Future<Either<HttpFailure, List<AvailableUser>>> getAvailableUsers() async {
    return await DioService.getArray<List<AvailableUser>>(
      '/users',
      (data) => data.map((item) => AvailableUser.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}
