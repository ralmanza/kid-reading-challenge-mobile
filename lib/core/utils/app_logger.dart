import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized logging system for the application
/// 
/// Usage:
/// ```dart
/// AppLogger.info('User logged in');
/// AppLogger.error('Failed to load data', error, stackTrace);
/// AppLogger.api('POST', '/validate-summary', statusCode: 200);
/// ```
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2, // Number of method calls to be displayed
      errorMethodCount: 8, // Number of method calls if stacktrace is provided
      lineLength: 120, // Width of the output
      colors: true, // Colorful log messages
      printEmojis: true, // Print an emoji for each log message
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart, // Show time
    ),
    level: kDebugMode ? Level.debug : Level.warning,
  );

  /// Log informational messages
  static void info(String message, [dynamic data]) {
    _logger.i(message, error: data);
  }

  /// Log debug messages (only in debug mode)
  static void debug(String message, [dynamic data]) {
    _logger.d(message, error: data);
  }

  /// Log warning messages
  static void warning(String message, [dynamic data]) {
    _logger.w(message, error: data);
  }

  /// Log error messages with optional error object and stack trace
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    
    // In production, report to error tracking service
    if (!kDebugMode) {
      _reportToErrorTracking(message, error, stackTrace);
    }
  }

  /// Log API calls with method, endpoint, and status code
  static void api(String method, String endpoint, {int? statusCode, dynamic data}) {
    if (kDebugMode) {
      final status = statusCode != null ? '[$statusCode]' : '';
      _logger.d('🌐 API $method $endpoint $status', error: data);
    }
  }

  /// Log performance metrics
  static void performance(String operation, Duration duration) {
    if (kDebugMode) {
      final ms = duration.inMilliseconds;
      final emoji = ms < 100 ? '⚡' : ms < 500 ? '🚀' : '🐌';
      _logger.i('$emoji $operation took ${ms}ms');
    }
  }

  /// Report errors to external tracking service (Firebase Crashlytics, Sentry, etc.)
  static void _reportToErrorTracking(String message, dynamic error, StackTrace? stackTrace) {
    // TODO: Integrate with Firebase Crashlytics or Sentry
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: message);
    // Sentry.captureException(error, stackTrace: stackTrace);
  }
}
