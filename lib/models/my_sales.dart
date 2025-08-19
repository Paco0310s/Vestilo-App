import 'package:vestilo_app/config/app_config.dart';

class MySale {
  final int id;
  final int productId;
  final int userId;
  final double salePrice;
  final double? comision;
  final bool comisionPaid;
  final String? paymentMethod;
  final DateTime soldAt;
  final DateTime createdAt;
  final MySaleProduct? product;

  MySale({
    required this.id,
    required this.productId,
    required this.userId,
    required this.salePrice,
    this.comision,
    required this.comisionPaid,
    this.paymentMethod,
    required this.soldAt,
    required this.createdAt,
    this.product,
  });

  factory MySale.fromJson(Map<String, dynamic> json) {
    return MySale(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      userId: json['user_id'] as int,
      salePrice: double.tryParse(json['sale_price'].toString()) ?? 0.0,
      comision: double.tryParse(json['comision'].toString()),
      comisionPaid: json['comision_paid'] as bool,
      paymentMethod: json['payment_method'] as String?,
      soldAt: DateTime.parse(json['sold_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      product: json['product'] != null ? MySaleProduct.fromJson(json['product'] as Map<String, dynamic>) : null,
    );
  }

  // Getter para mantener compatibilidad con la vista
  double get totalAmount => salePrice;
  double? get commission => comision;
  List<MySaleProduct> get products => product != null ? [product!] : [];
}

class MySaleProduct {
  final int id;
  final String name;
  final String? description;
  final String? color;
  final String? size;
  final double? purchasePrice;
  final List<ProductImage>? images;

  MySaleProduct({required this.id, required this.name, this.description, this.color, this.size, this.purchasePrice, this.images});

  factory MySaleProduct.fromJson(Map<String, dynamic> json) {
    return MySaleProduct(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      color: json['color'] as String?,
      size: json['size'] as String?,
      purchasePrice: json['purchase_price'] != null ? double.tryParse(json['purchase_price'].toString()) : null,
      images: json['images'] != null ? (json['images'] as List<dynamic>).map((item) => ProductImage.fromJson(item as Map<String, dynamic>)).toList() : null,
    );
  }

  // Obtener la URL de la primera imagen
  String? get imageUrl => images?.isNotEmpty == true ? images!.first.imageUrl : null;
}

class ProductImage {
  final int id;
  final int? fileId;
  final FileData? file;

  ProductImage({required this.id, this.fileId, this.file});

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] as int,
      fileId: json['file_id'] as int?,
      file: json['file'] != null ? FileData.fromJson(json['file'] as Map<String, dynamic>) : null,
    );
  }

  // Obtener la URL completa de la imagen
  String? get imageUrl {
    if (file?.path == null) return null;
    String path = file!.path!;
    // Remover diagonal inicial si existe para evitar duplicación
    if (path.startsWith('/')) {
      path = path.substring(1);
    }
    return '${AppConfig.baseServerUrl}/$path';
  }
}

class FileData {
  final int id;
  final String? path;

  FileData({required this.id, this.path});

  factory FileData.fromJson(Map<String, dynamic> json) {
    return FileData(id: json['id'] as int, path: json['path'] as String?);
  }
}

class MySalesResponse {
  final List<MySale> data;
  final MySalesPagination pagination;

  MySalesResponse({required this.data, required this.pagination});

  factory MySalesResponse.fromJson(Map<String, dynamic> json) {
    return MySalesResponse(
      data: (json['data'] as List<dynamic>).map((item) => MySale.fromJson(item as Map<String, dynamic>)).toList(),
      pagination: MySalesPagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }
}

class MySalesPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  MySalesPagination({required this.total, required this.page, required this.limit, required this.totalPages});

  factory MySalesPagination.fromJson(Map<String, dynamic> json) {
    return MySalesPagination(total: json['total'] as int, page: json['page'] as int, limit: json['limit'] as int, totalPages: json['totalPages'] as int);
  }
}
