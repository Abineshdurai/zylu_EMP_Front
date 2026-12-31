import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Callback type for supplying auth tokens dynamically (e.g., Sanctum/JWT).
typedef AuthTokenProvider = Future<String?> Function();

/// Attaches standard JSON headers and an optional Bearer token for future auth.
class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor({this._tokenProvider});

  final AuthTokenProvider? _tokenProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.putIfAbsent('Accept', () => 'application/json');
    if (options.data != null && options.contentType == null) {
      options.headers.putIfAbsent('Content-Type', () => 'application/json');
    }

    final token = await _tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}

/// Logs HTTP traffic exclusively in non-production builds when enabled.
class DevLoggingInterceptor extends Interceptor {
  DevLoggingInterceptor({required this.enabled});

  final bool enabled;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled && kDebugMode) {
      debugPrint(
        '--> ${options.method} ${options.uri} '
        '${options.queryParameters.isNotEmpty ? 'query=${options.queryParameters}' : ''}',
      );
      if (options.data != null) {
        debugPrint('    body: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled && kDebugMode) {
      debugPrint(
        '<-- ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled && kDebugMode) {
      debugPrint(
        '<-- ERROR ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.method} ${err.requestOptions.uri}: ${err.message}',
      );
    }
    handler.next(err);
  }
}
