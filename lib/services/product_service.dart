import 'dart:io';
import 'package:vestilo_app/models/either.dart';
import 'package:dio/dio.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/services/dio_service.dart';
import 'package:vestilo_app/services/image_compression_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';

class ProductService {
  static const String _baseEndpoint = '/products';

  // Métodos auxiliares para parsing seguro
  static int? _parseIntSafe(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _parseDoubleSafe(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Crear un nuevo producto
  static Future<Either<HttpFailure, Product>> createProduct(Product product) async {
    try {
      AppLogger.info('📦 Creando producto: ${product.name}');
      // Si hay imágenes usamos endpoint multipart
      if (product.images.isNotEmpty) {
        AppLogger.info('🖼️ Subiendo ${product.images.length} imágenes en multipart');

        // Comprimir imágenes antes de enviar
        final compressed = await ImageCompressionService.compressImages(product.images);
        final files = await Future.wait(
          compressed.map((file) async {
            final fileName = file.path.split(Platform.pathSeparator).last;
            return await MultipartFile.fromFile(file.path, filename: fileName);
          }),
        );

        final formData = FormData.fromMap({
          'name': product.name,
          'description': product.description,
          'color': product.color,
          'size': product.size,
          'purchase_price': product.purchasePrice,
          'sale_price': product.salePrice,
          'status': product.status.value,
          'images': files,
        });

        final Either<HttpFailure, Map<String, dynamic>> response = await DioService.postFormData('$_baseEndpoint/with-images', formData, (json) => json);

        return response.when((failure) => Either.failure(failure), (data) {
          try {
            final Product createdProduct = Product(
              id: data['id'] as int?,
              name: data['name'] as String,
              description: data['description'] as String?,
              color: data['color'] as String,
              size: data['size'] as String?,
              purchasePrice: (data['purchase_price'] as num).toDouble(),
              salePrice: (data['sale_price'] as num).toDouble(),
              status: ProductStatus.values.firstWhere((status) => status.value == data['status'], orElse: () => ProductStatus.inStock),
              images: [],
            );
            return Either.success(createdProduct);
          } catch (parseError) {
            AppLogger.error('💥 Error al parsear respuesta multipart: $parseError');
            return Either.failure(HttpFailure(message: 'Error al procesar la respuesta del servidor', statusCode: 500));
          }
        });
      }

      // Sin imágenes -> JSON normal
      final productData = {
        'name': product.name,
        'description': product.description,
        'color': product.color,
        'size': product.size,
        'purchase_price': product.purchasePrice,
        'sale_price': product.salePrice,
        'status': product.status.value,
      };
      final response = await DioService.post(_baseEndpoint, productData, (json) => json);

      return response.when((failure) => Either.failure(failure), (data) {
        try {
          final Product createdProduct = Product(
            id: data['id'] as int?,
            name: data['name'] as String,
            description: data['description'] as String?,
            color: data['color'] as String,
            size: data['size'] as String?,
            purchasePrice: (data['purchase_price'] as num).toDouble(),
            salePrice: (data['sale_price'] as num).toDouble(),
            status: ProductStatus.values.firstWhere((status) => status.value == data['status'], orElse: () => ProductStatus.inStock),
            images: [], // Las imágenes ya están en el servidor
          );

          AppLogger.info('✅ Producto creado exitosamente: ${createdProduct.name}');
          return Either.success(createdProduct);
        } catch (parseError) {
          AppLogger.error('💥 Error al parsear respuesta del producto: $parseError');
          return Either.failure(HttpFailure(message: 'Error al procesar la respuesta del servidor', statusCode: 500));
        }
      });
    } catch (error) {
      AppLogger.error('💥 Error al crear producto: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al crear producto', statusCode: 500));
    }
  }

  // Eliminado método mock de subida de imágenes (ahora se maneja en createProduct)

  /// Obtener lista de productos
  static Future<Either<HttpFailure, List<Product>>> getProducts({int page = 1, int limit = 20, String? search, ProductStatus? status}) async {
    try {
      AppLogger.info('📋 Obteniendo productos (página $page)');

      // Construir endpoint con query parameters
      String endpoint = '$_baseEndpoint?page=$page&limit=$limit';

      if (search != null && search.isNotEmpty) {
        endpoint += '&search=${Uri.encodeComponent(search)}';
      }

      if (status != null) {
        endpoint += '&status=${status.value}';
      }

      final Either<HttpFailure, List<Product>> response = await DioService.getArray(endpoint, (productsData) {
        return productsData.map((productJson) {
          // Parsear URLs de imágenes del backend
          List<String> imageUrls = [];
          if (productJson['images'] != null && productJson['images'] is List) {
            imageUrls = (productJson['images'] as List)
                .map((imageRecord) {
                  if (imageRecord['file'] != null && imageRecord['file']['path'] != null) {
                    return imageRecord['file']['path'] as String;
                  }
                  return null;
                })
                .where((path) => path != null)
                .cast<String>()
                .toList();
          }

          return Product(
            id: _parseIntSafe(productJson['id']),
            name: productJson['name'] as String,
            description: productJson['description'] as String?,
            color: productJson['color'] as String,
            size: productJson['size'] as String?,
            purchasePrice: _parseDoubleSafe(productJson['purchase_price']) ?? 0.0,
            salePrice: _parseDoubleSafe(productJson['sale_price']) ?? 0.0,
            status: ProductStatus.values.firstWhere((status) => status.value == productJson['status'], orElse: () => ProductStatus.inStock),
            images: [], // Imágenes locales vacías
            imageUrls: imageUrls, // URLs del servidor
          );
        }).toList();
      });

      return response.when((failure) => Either.failure(failure), (products) {
        AppLogger.info('✅ ${products.length} productos obtenidos');
        return Either.success(products);
      });
    } catch (error) {
      AppLogger.error('💥 Error al obtener productos: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al obtener productos', statusCode: 500));
    }
  }

  /// Obtener un producto por ID
  static Future<Either<HttpFailure, Product>> getProduct(int id) async {
    try {
      final Either<HttpFailure, Map<String, dynamic>> response = await DioService.get('$_baseEndpoint/$id', (json) => json);
      return response.when((failure) => Either.failure(failure), (data) {
        try {
          final productJson = data;
          final product = Product(
            id: productJson['id'] as int?,
            name: productJson['name'] as String,
            description: productJson['description'] as String?,
            color: productJson['color'] as String,
            size: productJson['size'] as String?,
            purchasePrice: (productJson['purchase_price'] as num?)?.toDouble() ?? 0.0,
            salePrice: (productJson['sale_price'] as num?)?.toDouble() ?? 0.0,
            status: ProductStatus.values.firstWhere((status) => status.value == productJson['status'], orElse: () => ProductStatus.inStock),
            images: [],
          );
          return Either.success(product);
        } catch (e) {
          return Either.failure(HttpFailure(message: 'Error parseando producto', statusCode: 500));
        }
      });
    } catch (error) {
      return Either.failure(HttpFailure(message: 'Error inesperado al obtener producto', statusCode: 500));
    }
  }

  /// Obtener estado de múltiples productos por IDs
  static Future<Either<HttpFailure, List<Map<String, dynamic>>>> getProductsStatus(List<int> ids) async {
    try {
      final qp = ids.isEmpty ? '' : '?ids=${ids.join(',')}';
      final response = await DioService.getArray('$_baseEndpoint/status$qp', (data) => data);
      return response.when((failure) => Either.failure(failure), (data) {
        try {
          final out = data.map<Map<String, dynamic>>((e) => {'id': (e['id'] as num).toInt(), 'status': e['status'] as String}).toList();
          return Either.success(out);
        } catch (e) {
          return Either.failure(HttpFailure(message: 'Error parseando estados', statusCode: 500));
        }
      });
    } catch (e) {
      return Either.failure(HttpFailure(message: 'Error inesperado obteniendo estados', statusCode: 500));
    }
  }

  /// Actualizar un producto
  static Future<Either<HttpFailure, Product>> updateProduct(Product product) async {
    try {
      if (product.id == null) {
        return Either.failure(HttpFailure(message: 'ID del producto requerido para actualizar', statusCode: 400));
      }

      AppLogger.info('📝 Actualizando producto: ${product.name}');

      final Map<String, dynamic> productData = {
        'name': product.name,
        'description': product.description,
        'color': product.color,
        'size': product.size,
        'purchase_price': product.purchasePrice,
        'sale_price': product.salePrice,
        'status': product.status.value,
      };

      final Either<HttpFailure, Map<String, dynamic>> response = await DioService.put('$_baseEndpoint/${product.id}', productData, (json) => json);

      return response.when((failure) => Either.failure(failure), (data) {
        AppLogger.info('✅ Producto actualizado exitosamente');
        return Either.success(product);
      });
    } catch (error) {
      AppLogger.error('💥 Error al actualizar producto: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al actualizar producto', statusCode: 500));
    }
  }

  /// Eliminar un producto
  static Future<Either<HttpFailure, void>> deleteProduct(int productId) async {
    try {
      AppLogger.info('🗑️ Eliminando producto ID: $productId');

      final Either<HttpFailure, bool> response = await DioService.delete('$_baseEndpoint/$productId');

      return response.when((failure) => Either.failure(failure), (success) {
        AppLogger.info('✅ Producto eliminado exitosamente');
        return Either.success(null);
      });
    } catch (error) {
      AppLogger.error('💥 Error al eliminar producto: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al eliminar producto', statusCode: 500));
    }
  }

  /// Obtener productos asignados al usuario actual
  static Future<Either<HttpFailure, List<Product>>> getAssignedProducts({int page = 1, int limit = 20}) async {
    try {
      AppLogger.info('🎯 Obteniendo productos asignados (página $page)');

      String endpoint = '$_baseEndpoint/assigned?page=$page&limit=$limit';

      final Either<HttpFailure, List<Product>> response = await DioService.getArray(endpoint, (productsData) {
        return productsData.map((productJson) {
          // Parsear URLs de imágenes del backend
          List<String> imageUrls = [];
          if (productJson['images'] != null && productJson['images'] is List) {
            imageUrls = (productJson['images'] as List)
                .map((imageRecord) {
                  if (imageRecord['file'] != null && imageRecord['file']['path'] != null) {
                    return imageRecord['file']['path'] as String;
                  }
                  return null;
                })
                .where((path) => path != null)
                .cast<String>()
                .toList();
          }

          return Product(
            id: _parseIntSafe(productJson['id']),
            name: productJson['name'] as String,
            description: productJson['description'] as String?,
            color: productJson['color'] as String,
            size: productJson['size'] as String?,
            purchasePrice: _parseDoubleSafe(productJson['purchase_price']) ?? 0.0,
            salePrice: _parseDoubleSafe(productJson['sale_price']) ?? 0.0,
            status: ProductStatus.values.firstWhere((status) => status.value == productJson['status'], orElse: () => ProductStatus.inStock),
            images: [], // Imágenes locales vacías
            imageUrls: imageUrls, // URLs del servidor
          );
        }).toList();
      });

      return response.when((failure) => Either.failure(failure), (products) {
        AppLogger.info('✅ ${products.length} productos asignados obtenidos');
        return Either.success(products);
      });
    } catch (error) {
      AppLogger.error('💥 Error al obtener productos asignados: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al obtener productos asignados', statusCode: 500));
    }
  }
}
