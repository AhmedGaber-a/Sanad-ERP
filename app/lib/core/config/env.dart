/// Environment configuration supplied at build/run time via `--dart-define`.
abstract final class Env {
  /// Base URL of the Sanad website API (no trailing slash).
  static const String rawApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    final trimmed = rawApiBaseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static bool get isConfigured => apiBaseUrl.isNotEmpty;
}
