import 'package:dio/dio.dart';

/// Unified error type for the app.
/// All API/network errors are normalized to this.
class AppError implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? fieldErrors;
  final AppErrorType type;

  const AppError({
    required this.message,
    this.statusCode,
    this.fieldErrors,
    this.type = AppErrorType.unknown,
  });

  factory AppError.fromDio(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const AppError(message: 'No internet connection. Please check your network.', type: AppErrorType.network);
    }
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    final serverMsg = data is Map ? (data['message'] as String? ?? data['detail'] as String?) : null;
    final fieldErrors = data is Map ? data['errors'] as Map<String, dynamic>? : null;

    if (statusCode == 401) return const AppError(message: 'Session expired. Please log in again.', statusCode: 401, type: AppErrorType.auth);
    if (statusCode == 403) return const AppError(message: 'You don\'t have permission to do this.', statusCode: 403, type: AppErrorType.auth);
    if (statusCode == 404) return AppError(message: serverMsg ?? 'Resource not found.', statusCode: 404, type: AppErrorType.notFound);
    if (statusCode == 422 || statusCode == 400) return AppError(message: serverMsg ?? 'Invalid data. Please check your input.', statusCode: statusCode, fieldErrors: fieldErrors, type: AppErrorType.validation);
    if (statusCode != null && statusCode >= 500) return const AppError(message: 'Server error. Please try again later.', type: AppErrorType.server);

    return AppError(message: serverMsg ?? 'Something went wrong. Please try again.', statusCode: statusCode, type: AppErrorType.unknown);
  }

  factory AppError.network() => const AppError(message: 'No internet connection.', type: AppErrorType.network);

  @override
  String toString() => message;
}

enum AppErrorType { network, auth, validation, notFound, server, unknown }
