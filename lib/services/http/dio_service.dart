import 'dart:io';
import 'package:dio/dio.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/services/http/http_service_scheme.dart';
import 'package:vestilo_app/utils/app_logger.dart';

class DioService extends HttpServiceScheme {
  late final Dio _dio;

  DioService({String? baseUrl}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? '',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );

    // Interceptor para logging
    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true, logPrint: (object) => AppLogger.info(object.toString())));
  }

  // Método privado para manejar errores
  Either<HttpFailure, T> _handleError<T>(DioException error) {
    AppLogger.error('DioError: ${error.type} - ${error.message}');

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Either.failure(HttpFailure.timeout());

      case DioExceptionType.connectionError:
        return Either.failure(HttpFailure.connectionError());

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        String message = 'Error del servidor';

        if (error.response?.data is Map<String, dynamic>) {
          final data = error.response!.data as Map<String, dynamic>;
          message = data['message'] ?? data['error'] ?? message;
        } else if (error.response?.data is String) {
          message = error.response!.data as String;
        }

        return Either.failure(HttpFailure.serverError(statusCode, message));

      case DioExceptionType.cancel:
        return Either.failure(HttpFailure.unexpectedError('Solicitud cancelada'));

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return Either.failure(HttpFailure.connectionError());
        }
        return Either.failure(HttpFailure.unexpectedError(error.message ?? 'Error desconocido'));

      default:
        return Either.failure(HttpFailure.unexpectedError(error.message ?? 'Error desconocido'));
    }
  }

  @override
  Future<Either<HttpFailure, T>> get<T>(String url, T Function(Map<String, dynamic>) fromJson) async {
    try {
      AppLogger.info('GET Request: $url');

      final response = await _dio.get(url);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        final result = fromJson(data);
        return Either.success(result);
      } else {
        return Either.failure(HttpFailure.serverError(response.statusCode ?? 0, 'Error en la respuesta del servidor'));
      }
    } on DioException catch (error) {
      return _handleError<T>(error);
    } catch (error) {
      AppLogger.error('Unexpected error in GET: $error');
      return Either.failure(HttpFailure.unexpectedError(error.toString()));
    }
  }

  @override
  Future<Either<HttpFailure, T>> post<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson) async {
    try {
      AppLogger.info('POST Request: $url');
      AppLogger.info('POST Data: $data');

      final response = await _dio.post(url, data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        final result = fromJson(responseData);
        return Either.success(result);
      } else {
        return Either.failure(HttpFailure.serverError(response.statusCode ?? 0, 'Error en la respuesta del servidor'));
      }
    } on DioException catch (error) {
      return _handleError<T>(error);
    } catch (error) {
      AppLogger.error('Unexpected error in POST: $error');
      return Either.failure(HttpFailure.unexpectedError(error.toString()));
    }
  }

  @override
  Future<Either<HttpFailure, T>> put<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson) async {
    try {
      AppLogger.info('PUT Request: $url');
      AppLogger.info('PUT Data: $data');

      final response = await _dio.put(url, data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        final result = fromJson(responseData);
        return Either.success(result);
      } else {
        return Either.failure(HttpFailure.serverError(response.statusCode ?? 0, 'Error en la respuesta del servidor'));
      }
    } on DioException catch (error) {
      return _handleError<T>(error);
    } catch (error) {
      AppLogger.error('Unexpected error in PUT: $error');
      return Either.failure(HttpFailure.unexpectedError(error.toString()));
    }
  }

  @override
  Future<Either<HttpFailure, T>> patch<T>(String url, Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson) async {
    try {
      AppLogger.info('PATCH Request: $url');
      AppLogger.info('PATCH Data: $data');

      final response = await _dio.patch(url, data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        final result = fromJson(responseData);
        return Either.success(result);
      } else {
        return Either.failure(HttpFailure.serverError(response.statusCode ?? 0, 'Error en la respuesta del servidor'));
      }
    } on DioException catch (error) {
      return _handleError<T>(error);
    } catch (error) {
      AppLogger.error('Unexpected error in PATCH: $error');
      return Either.failure(HttpFailure.unexpectedError(error.toString()));
    }
  }

  @override
  Future<Either<HttpFailure, bool>> delete(String url) async {
    try {
      AppLogger.info('DELETE Request: $url');

      final response = await _dio.delete(url);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return Either.success(true);
      } else {
        return Either.failure(HttpFailure.serverError(response.statusCode ?? 0, 'Error en la respuesta del servidor'));
      }
    } on DioException catch (error) {
      return _handleError<bool>(error);
    } catch (error) {
      AppLogger.error('Unexpected error in DELETE: $error');
      return Either.failure(HttpFailure.unexpectedError(error.toString()));
    }
  }

  // Métodos adicionales para configuración
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void removeAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  void setBaseUrl(String baseUrl) {
    _dio.options.baseUrl = baseUrl;
  }
}
