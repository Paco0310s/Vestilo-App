import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';

abstract class HttpServiceScheme {
  Future<Either<HttpFailure, T>> get<T>(String url, T Function(Map<String, dynamic>) fromJson);
  Future<Either<HttpFailure, T>> post<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson);
  Future<Either<HttpFailure, T>> put<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson);
  Future<Either<HttpFailure, T>> patch<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson);
  Future<Either<HttpFailure, bool>> delete(String url);
}
