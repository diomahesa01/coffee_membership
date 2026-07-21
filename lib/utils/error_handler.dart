import 'logger.dart';

class AppException implements Exception {
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  AppException(this.message, {this.code, this.stackTrace}) {
    Logger.error('$code: $message');
  }

  @override
  String toString() => message;
}

class FirebaseExceptionHandler {
  static String handle(dynamic error, {String fallback = 'Terjadi kesalahan'}) {
    if (error is AppException) return error.message;
    if (error is String) return error;

    Logger.error('Unhandled error: $error');
    return fallback;
  }
}
