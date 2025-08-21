import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/services/dio_service.dart';

class ProductsService {
  // Obtener todos los productos
  static Future<Either<HttpFailure, List<Product>>> getProducts() async {
    return await DioService.getArray<List<Product>>('/products', (data) => data.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList());
  }

  // Obtener un producto por ID
  static Future<Either<HttpFailure, Product>> getProduct(int id) async {
    return await DioService.get<Product>('/products/$id', (data) => Product.fromJson(data));
  }

  // Crear un nuevo producto
  static Future<Either<HttpFailure, Product>> createProduct(Product product) async {
    return await DioService.post<Product>('/products', product.toJson(), (data) => Product.fromJson(data));
  }

  // Actualizar un producto
  static Future<Either<HttpFailure, Product>> updateProduct(int id, Product product) async {
    return await DioService.put<Product>('/products/$id', product.toJson(), (data) => Product.fromJson(data));
  }

  // Eliminar un producto
  static Future<Either<HttpFailure, bool>> deleteProduct(int id) async {
    return await DioService.delete('/products/$id');
  }
}
