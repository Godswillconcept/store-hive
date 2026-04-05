// ignore_for_file: avoid_print

/// Severity levels for log messages
enum LogLevel { debug, info, success, warning, error }

/// A standardized, structured logger for the StoreHive Admin app.
///
/// Usage:
///   AppLogger.info('DashboardPage', 'Stats loaded');
///   AppLogger.error('AddProduct', 'Upload failed', error: e);
///   AppLogger.http('POST', '/api/admin/products', status: 201);
class AppLogger {
  static bool _enabled = true;

  static void disable() => _enabled = false;
  static void enable() => _enabled = true;

  // ─── Log Level Methods ─────────────────────────────────────────────────────

  static void debug(String tag, String message) =>
      _log(LogLevel.debug, tag, message);

  static void info(String tag, String message) =>
      _log(LogLevel.info, tag, message);

  static void success(String tag, String message) =>
      _log(LogLevel.success, tag, message);

  static void warning(String tag, String message) =>
      _log(LogLevel.warning, tag, message);

  static void error(String tag, String message,
      {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, tag, message);
    if (error != null) print('${_prefix(LogLevel.error)}  ↳ $error');
    if (stackTrace != null) print('${_prefix(LogLevel.error)}  ↳ $stackTrace');
  }

  // ─── HTTP Logging ──────────────────────────────────────────────────────────

  static void httpRequest(String method, String url, {dynamic body}) {
    if (!_enabled) return;
    print('┌─────────────────────────────────────────');
    print('│ 📡 $method → $url');
    if (body != null) print('│ 📦 Body: $body');
    print('└─────────────────────────────────────────');
  }

  static void httpResponse(String method, String url, int? status,
      {dynamic body}) {
    if (!_enabled) return;
    final isOk = (status ?? 0) >= 200 && (status ?? 0) < 300;
    final icon = isOk ? '✅' : '⚠️';
    print('┌─────────────────────────────────────────');
    print('│ $icon $method [$status] ← $url');
    if (body != null) print('│ 📄 Response: $body');
    print('└─────────────────────────────────────────');
  }

  static void httpError(String method, String url, {Object? error}) {
    if (!_enabled) return;
    print('┌─────────────────────────────────────────');
    print('│ ❌ $method ERROR → $url');
    if (error != null) print('│ ‼️  $error');
    print('└─────────────────────────────────────────');
  }

  // ─── Internal ─────────────────────────────────────────────────────────────

  static String _prefix(LogLevel level) {
    switch (level) {
      case LogLevel.debug:   return '[DEBUG] 🔍';
      case LogLevel.info:    return '[INFO]  ℹ️ ';
      case LogLevel.success: return '[OK]    ✅';
      case LogLevel.warning: return '[WARN]  ⚠️ ';
      case LogLevel.error:   return '[ERROR] ❌';
    }
  }

  static void _log(LogLevel level, String tag, String message) {
    if (!_enabled) return;
    print('${_prefix(level)} [$tag] $message');
  }
}
