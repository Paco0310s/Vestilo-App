import 'dart:io';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/services/dio_service.dart';
import 'package:vestilo_app/services/image_compression_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';

class ProductService {
  static const String _baseEndpoint = '/products';

  /// Crear un nuevo producto
  static Future<Either<HttpFailure, Product>> createProduct(Product product) async {
    try {
      AppLogger.info('📦 Creando producto: ${product.name}');

      // Primero comprimir y subir las imágenes
      List<String> imageUrls = [];
      if (product.images.isNotEmpty) {
        final Either<HttpFailure, List<String>> imagesResult = await _uploadProductImages(product.images);

        final result = imagesResult.when((failure) => failure, (urls) {
          imageUrls = urls;
          return null;
        });

        if (result != null) {
          return Either.failure(result);
        }
      }

      // Crear el producto en el backend
      final Map<String, dynamic> productData = {
        'name': product.name,
        'description': product.description,
        'color': product.color,
        'size': product.size,
        'purchase_price': product.purchasePrice,
        'sale_price': product.salePrice,
        'status': product.status.value,
        'images': imageUrls,
      };

      final Either<HttpFailure, Map<String, dynamic>> response = await DioService.post(_baseEndpoint, productData, (json) => json);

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

  /// Subir imágenes del producto usando API simple (sin FormData por ahora)
  static Future<Either<HttpFailure, List<String>>> _uploadProductImages(List<File> images) async {
    try {
      AppLogger.info('📸 Preparando ${images.length} imágenes para subir...');

      // Comprimir imágenes primero
      final List<File> compressedImages = await ImageCompressionService.compressImages(images);

      if (compressedImages.isEmpty) {
        return Either.failure(HttpFailure(message: 'No se pudieron comprimir las imágenes', statusCode: 400));
      }

      // Por ahora, simular la subida y devolver URLs ficticias
      // TODO: Implementar subida real cuando el endpoint esté listo
      final List<String> mockImageUrls = compressedImages.asMap().entries.map((entry) {
        final int index = entry.key;
        return '/images/products/product_${DateTime.now().millisecondsSinceEpoch}_$index.jpg';
      }).toList();

      AppLogger.info('✅ ${mockImageUrls.length} imágenes "subidas" (simulado)');
      AppLogger.info('🔗 URLs: ${mockImageUrls.join(', ')}');

      // Limpiar archivos temporales
      await ImageCompressionService.cleanupTempFiles();

      return Either.success(mockImageUrls);
    } catch (error) {
      AppLogger.error('💥 Error al procesar imágenes: $error');

      return Either.failure(HttpFailure(message: 'Error inesperado al procesar imágenes', statusCode: 500));
    }
  }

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

      final Either<HttpFailure, Map<String, dynamic>> response = await DioService.get(endpoint, (json) => json);

      return response.when((failure) => Either.failure(failure), (data) {
        try {
          final List<dynamic> productsData = data['products'] ?? data['data'] ?? [];
          final List<Product> products = productsData.map((productJson) {
            return Product(
              id: productJson['id'] as int?,
              name: productJson['name'] as String,
              description: productJson['description'] as String?,
              color: productJson['color'] as String,
              size: productJson['size'] as String?,
              purchasePrice: (productJson['purchase_price'] as num).toDouble(),
              salePrice: (productJson['sale_price'] as num).toDouble(),
              status: ProductStatus.values.firstWhere((status) => status.value == productJson['status'], orElse: () => ProductStatus.inStock),
              images: [], // TODO: Manejar URLs de imágenes si es necesario
            );
          }).toList();

          AppLogger.info('✅ ${products.length} productos obtenidos');
          return Either.success(products);
        } catch (parseError) {
          AppLogger.error('💥 Error al parsear productos: $parseError');
          return Either.failure(HttpFailure(message: 'Error al procesar la respuesta del servidor', statusCode: 500));
        }
      });
    } catch (error) {
      AppLogger.error('💥 Error al obtener productos: $error');
      return Either.failure(HttpFailure(message: 'Error inesperado al obtener productos', statusCode: 500));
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
}
