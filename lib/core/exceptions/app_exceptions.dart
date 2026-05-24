abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'NETWORK_ERROR',
    originalError: originalError,
  );
}

class StorageException extends AppException {
  StorageException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'STORAGE_ERROR',
    originalError: originalError,
  );
}

class CameraException extends AppException {
  CameraException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'CAMERA_ERROR',
    originalError: originalError,
  );
}

class StreamException extends AppException {
  StreamException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'STREAM_ERROR',
    originalError: originalError,
  );
}

class AuthException extends AppException {
  AuthException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'AUTH_ERROR',
    originalError: originalError,
  );
}

class SecurityException extends AppException {
  SecurityException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
    message: message,
    code: code ?? 'SECURITY_ERROR',
    originalError: originalError,
  );
}
