class HttpFailure {
  final String message;
  final int? statusCode;
  final String? type;

  const HttpFailure({required this.message, this.statusCode, this.type});

  factory HttpFailure.connectionError() {
    return const HttpFailure(message: 'Error de conexión. Verifica tu conexión a internet.', type: 'CONNECTION_ERROR');
  }

  factory HttpFailure.timeout() {
    return const HttpFailure(message: 'Tiempo de espera agotado. Inténtalo de nuevo.', type: 'TIMEOUT_ERROR');
  }

  factory HttpFailure.serverError(int statusCode, String message) {
    return HttpFailure(message: message, statusCode: statusCode, type: 'SERVER_ERROR');
  }

  factory HttpFailure.unexpectedError(String message) {
    return HttpFailure(message: 'Error inesperado: $message', type: 'UNEXPECTED_ERROR');
  }

  @override
  String toString() {
    return 'HttpFailure(message: $message, statusCode: $statusCode, type: $type)';
  }
}
