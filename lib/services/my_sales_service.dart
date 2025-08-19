import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/my_sales.dart';
import 'package:vestilo_app/services/dio_service.dart';

class MySalesService {
  // Obtener las ventas del usuario autenticado
  static Future<Either<HttpFailure, MySalesResponse>> getMySales({int page = 1, int limit = 20}) async {
    final url = '/sales/my-sales?page=$page&limit=$limit';

    final resp = await DioService.get(url, (json) => MySalesResponse.fromJson(json));
    return resp.when((failure) => Either.failure(failure), (data) => Either.success(data));
  }
}
