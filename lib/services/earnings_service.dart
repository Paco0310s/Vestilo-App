import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/earnings.dart';
import 'package:vestilo_app/services/dio_service.dart';

class EarningsService {
  // Obtener estadísticas de ganancias del usuario autenticado
  static Future<Either<HttpFailure, EarningsResponse>> getMyEarnings({String period = 'month'}) async {
    final url = '/sales/my-earnings?period=$period';

    final resp = await DioService.get(url, (json) => EarningsResponse.fromJson(json));
    return resp.when((failure) => Either.failure(failure), (data) => Either.success(data));
  }
}
