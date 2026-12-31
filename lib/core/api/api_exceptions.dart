import 'package:dio/dio.dart';

/// Base exception for all API and networking failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
    this.isCancelled = false,
  });

  final String message;
  final int? statusCode;

  /// Laravel-style validation error map (`{ "email": ["Already taken."] }`).
  final Map<String, List<String>> fieldErrors;

  final bool isNetworkError;
  final bool isCancelled;

  /// Returns the first validation error for [field], if present.
  String? fieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  /// Maps any [DioException] into a user-friendly [ApiException].
  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'The request timed out. Please check your connection and try again.',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach the server. Please check your internet connection.',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'The request was cancelled.',
          isCancelled: true,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'A secure connection could not be established with the server.',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message?.isNotEmpty == true
              ? 'Network error: ${error.message}'
              : 'An unexpected network error occurred. Please try again.',
          isNetworkError: true,
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String? serverMessage;
    final fieldErrors = <String, List<String>>{};

    if (data is Map) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        serverMessage = rawMessage.trim();
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            fieldErrors[key] = value.map((e) => e.toString()).toList();
          } else if (value != null) {
            fieldErrors[key] = [value.toString()];
          }
        }
      }
    }

    final fallbackMessage = switch (statusCode) {
      400 => 'Invalid request. Please review the submitted details.',
      401 => 'Your session has expired. Please sign in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested employee record could not be found.',
      409 => 'A conflict occurred with an existing employee record.',
      422 => 'Please fix the highlighted validation errors and try again.',
      429 => 'Too many requests. Please wait a moment and try again.',
      final code? when code >= 500 => 'Server error ($code). Please try again later.',
      _ => 'Request failed. Please try again.',
    };

    return ApiException(
      message: serverMessage ?? fallbackMessage,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Exception thrown when no real internet access is available.
class NoInternetException extends ApiException {
  const NoInternetException({
    super.message = 'No internet connection. Please reconnect and try again.',
  }) : super(isNetworkError: true);
}
