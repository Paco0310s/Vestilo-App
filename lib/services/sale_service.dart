import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/modules/sales/sale_models.dart';
import 'package:vestilo_app/services/dio_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';

class SaleService {
  static const String _baseEndpoint = '/sales';

  // Registrar una sola venta
  static Future<Either<HttpFailure, Map<String, dynamic>>> createSale({
    required int productId,
    required int userId,
    required double salePrice,
    DateTime? soldAt,
    double? comision,
    bool? comisionPaid,
    PaymentMethod? paymentMethod, // actualmente backend no lo recibe, se deja para futura expansión
  }) async {
    final payload = {
      'product_id': productId,
      'user_id': userId,
      'sale_price': salePrice,
      if (soldAt != null) 'sold_at': soldAt.toIso8601String(),
      if (comision != null) 'comision': comision,
      if (comisionPaid != null) 'comision_paid': comisionPaid,
      if (paymentMethod != null) 'payment_method': paymentMethod.value, // ignorado por backend si no existe
    };
    final resp = await DioService.post(_baseEndpoint, payload, (json) => json);
    return resp.when((failure) => Either.failure(failure), (data) => Either.success(data));
  }

  // Registrar todas las ventas del borrador (una por ítem) devolviendo cuántas tuvieron éxito
  static Future<(int success, int failed, List<HttpFailure> errors)> createSalesBatch({required SaleDraft draft, required int userId}) async {
    int ok = 0;
    int fail = 0;
    final errors = <HttpFailure>[];
    for (final item in draft.items) {
      // Pre-validación: evitar enviar si ya vendido (opcional: podría omitirse para performance y confiar en backend)
      final result = await createSale(
        productId: item.productId,
        userId: userId,
        salePrice: item.finalPrice,
        paymentMethod: draft.paymentMethod,
        // Comisión calculada en backend, no se envía
      );
      result.when(
        (failure) {
          fail += 1;
          errors.add(failure);
          AppLogger.error('Error registrando venta producto ${item.productId}: ${failure.message}');
        },
        (data) {
          ok += 1;
          AppLogger.info('Venta registrada producto ${item.productId}');
        },
      );
    }
    return (ok, fail, errors);
  }
}
