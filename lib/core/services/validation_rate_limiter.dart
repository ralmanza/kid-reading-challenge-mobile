import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// Limitador de intentos de validación para prevenir abuso del sistema
///
/// Límites implementados:
/// - Máximo 10 validaciones por día
/// - Máximo 3 validaciones por hora
class ValidationRateLimiter {
  static const String _keyDailyCount = 'validation_daily_count';
  static const String _keyDailyDate = 'validation_daily_date';
  static const String _keyHourlyCount = 'validation_hourly_count';
  static const String _keyHourlyTimestamp = 'validation_hourly_timestamp';

  static const int maxDailyAttempts = 30;
  static const int maxHourlyAttempts = 10;

  /// Verifica si el usuario puede hacer una validación
  static Future<RateLimitResult> canAttempt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();

      // Verificar límite diario
      final dailyResult = await _checkDailyLimit(prefs, now);
      if (!dailyResult.allowed) {
        return dailyResult;
      }

      // Verificar límite por hora
      final hourlyResult = await _checkHourlyLimit(prefs, now);
      if (!hourlyResult.allowed) {
        return hourlyResult;
      }

      return RateLimitResult.allowed();
    } catch (e, stackTrace) {
      AppLogger.error('Error checking rate limit', e, stackTrace);
      // En caso de error, permitir el intento
      return RateLimitResult.allowed();
    }
  }

  /// Registra un intento de validación
  static Future<void> recordAttempt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();

      // Registrar intento diario
      await _recordDailyAttempt(prefs, now);

      // Registrar intento por hora
      await _recordHourlyAttempt(prefs, now);
    } catch (e, stackTrace) {
      AppLogger.error('Error recording attempt', e, stackTrace);
    }
  }

  /// Obtiene el número de intentos restantes hoy
  static Future<int> getRemainingDailyAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();

      final savedDate = prefs.getString(_keyDailyDate);
      final today = _getDateString(now);

      // Si es un nuevo día, resetear
      if (savedDate != today) {
        return maxDailyAttempts;
      }

      final count = prefs.getInt(_keyDailyCount) ?? 0;
      return maxDailyAttempts - count;
    } catch (e) {
      return maxDailyAttempts;
    }
  }

  /// Obtiene el número de intentos restantes en esta hora
  static Future<int> getRemainingHourlyAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();

      final savedTimestamp = prefs.getInt(_keyHourlyTimestamp);
      if (savedTimestamp == null) {
        return maxHourlyAttempts;
      }

      final savedTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
      final hoursDifference = now.difference(savedTime).inHours;

      // Si pasó más de 1 hora, resetear
      if (hoursDifference >= 1) {
        return maxHourlyAttempts;
      }

      final count = prefs.getInt(_keyHourlyCount) ?? 0;
      return maxHourlyAttempts - count;
    } catch (e) {
      return maxHourlyAttempts;
    }
  }

  /// Resetea todos los contadores (útil para testing)
  static Future<void> reset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyDailyCount);
      await prefs.remove(_keyDailyDate);
      await prefs.remove(_keyHourlyCount);
      await prefs.remove(_keyHourlyTimestamp);
    } catch (e, stackTrace) {
      AppLogger.error('Error resetting rate limiter', e, stackTrace);
    }
  }

  // Métodos privados

  static Future<RateLimitResult> _checkDailyLimit(
    SharedPreferences prefs,
    DateTime now,
  ) async {
    final savedDate = prefs.getString(_keyDailyDate);
    final today = _getDateString(now);

    // Si es un nuevo día, resetear contador
    if (savedDate != today) {
      await prefs.setString(_keyDailyDate, today);
      await prefs.setInt(_keyDailyCount, 0);
      return RateLimitResult.allowed();
    }

    // Verificar contador del día
    final count = prefs.getInt(_keyDailyCount) ?? 0;
    if (count >= maxDailyAttempts) {
      return RateLimitResult.denied(
        'Has alcanzado el límite de $maxDailyAttempts validaciones por día. '
        'Intenta de nuevo mañana.',
      );
    }

    return RateLimitResult.allowed();
  }

  static Future<RateLimitResult> _checkHourlyLimit(
    SharedPreferences prefs,
    DateTime now,
  ) async {
    final savedTimestamp = prefs.getInt(_keyHourlyTimestamp);

    // Si no hay timestamp guardado, permitir
    if (savedTimestamp == null) {
      return RateLimitResult.allowed();
    }

    final savedTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
    final hoursDifference = now.difference(savedTime).inHours;

    // Si pasó más de 1 hora, resetear contador
    if (hoursDifference >= 1) {
      await prefs.setInt(_keyHourlyTimestamp, now.millisecondsSinceEpoch);
      await prefs.setInt(_keyHourlyCount, 0);
      return RateLimitResult.allowed();
    }

    // Verificar contador de la hora
    final count = prefs.getInt(_keyHourlyCount) ?? 0;
    if (count >= maxHourlyAttempts) {
      final minutesRemaining = 60 - now.difference(savedTime).inMinutes;
      return RateLimitResult.denied(
        'Has alcanzado el límite de $maxHourlyAttempts validaciones por hora. '
        'Intenta de nuevo en $minutesRemaining minutos.',
      );
    }

    return RateLimitResult.allowed();
  }

  static Future<void> _recordDailyAttempt(
    SharedPreferences prefs,
    DateTime now,
  ) async {
    final today = _getDateString(now);
    final savedDate = prefs.getString(_keyDailyDate);

    if (savedDate != today) {
      await prefs.setString(_keyDailyDate, today);
      await prefs.setInt(_keyDailyCount, 1);
    } else {
      final count = prefs.getInt(_keyDailyCount) ?? 0;
      await prefs.setInt(_keyDailyCount, count + 1);
    }
  }

  static Future<void> _recordHourlyAttempt(
    SharedPreferences prefs,
    DateTime now,
  ) async {
    final savedTimestamp = prefs.getInt(_keyHourlyTimestamp);

    if (savedTimestamp == null) {
      await prefs.setInt(_keyHourlyTimestamp, now.millisecondsSinceEpoch);
      await prefs.setInt(_keyHourlyCount, 1);
    } else {
      final savedTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
      final hoursDifference = now.difference(savedTime).inHours;

      if (hoursDifference >= 1) {
        await prefs.setInt(_keyHourlyTimestamp, now.millisecondsSinceEpoch);
        await prefs.setInt(_keyHourlyCount, 1);
      } else {
        final count = prefs.getInt(_keyHourlyCount) ?? 0;
        await prefs.setInt(_keyHourlyCount, count + 1);
      }
    }
  }

  static String _getDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

/// Resultado de la verificación de límite de intentos
class RateLimitResult {
  final bool allowed;
  final String message;

  RateLimitResult.allowed()
      : allowed = true,
        message = '';

  RateLimitResult.denied(this.message) : allowed = false;
}
