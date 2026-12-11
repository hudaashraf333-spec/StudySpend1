/// Runtime configuration passed at build/run time with --dart-define.
///
/// The Flutter app never contains an LLM API key. It talks only to the Node
/// proxy configured via AI_PROXY_URL.
class AppConfig {
  const AppConfig._();

  static const String aiProxyUrl = String.fromEnvironment(
    'AI_PROXY_URL',
    defaultValue: '',
  );

  static const Duration aiRequestTimeout = Duration(seconds: 20);

  static bool get hasAiProxy => aiProxyUrl.trim().isNotEmpty;

  static Uri? endpoint(String path) {
    final trimmed = aiProxyUrl.trim();
    if (trimmed.isEmpty) return null;
    final base = trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.tryParse('$base$cleanPath');
  }
}
