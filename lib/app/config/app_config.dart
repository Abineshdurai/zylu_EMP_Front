import 'package:flutter/foundation.dart';

/// Centralized application configuration for Zylu EMS.
///
/// The API base URL can be overridden at build time using:
/// `--dart-define=API_BASE_URL=https://your-domain.com/api`
abstract final class AppConfig {
  static const String appName = 'zylu EMS';

  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');
  static const String _defaultBaseUrl = 'http://192.168.1.16:8000/api';

  static const bool enableMockFallback = bool.fromEnvironment(
    'ENABLE_MOCK_FALLBACK',
    defaultValue: false,
  );

  /// Active Laravel API base URL.
  static String get baseUrl => _baseUrlOverride.isNotEmpty
      ? _normalizeBaseUrl(_baseUrlOverride)
      : _defaultBaseUrl;

  /// Log HTTP traffic only in debug builds.
  static bool get enableLogging => kDebugMode;

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
