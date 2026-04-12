class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ValidationException extends ApiException {
  final Map<String, String> errors;

  ValidationException({
    required String message,
    int? statusCode,
    required this.errors,
  }) : super(message, statusCode: statusCode);
}

class MfaRequiredException extends ApiException {
  const MfaRequiredException(super.message, {super.statusCode});
}
