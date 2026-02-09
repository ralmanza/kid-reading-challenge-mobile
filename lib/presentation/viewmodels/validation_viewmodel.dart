import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/analytics_service.dart';
import '../../core/services/validation_rate_limiter.dart';
import '../../core/utils/app_logger.dart';
import '../../data/repositories/summary_repository.dart';
import 'validation_state.dart';

/// ViewModel for handling summary validation logic
/// 
/// Implements MVVM pattern keeping business logic separated from UI.
/// Manages validation state, rate limiting, and error tracking.
class ValidationViewModel extends StateNotifier<ValidationState> {
  final SummaryRepository _repository;

  ValidationViewModel(this._repository) : super(const ValidationInitial());

  Future<void> validateSummary(ValidationInput input) async {
    final inputError = _validateInput(input);
    if (inputError != null) {
      AnalyticsService.instance.logValidationError(
        errorType: 'validation_error',
        errorMessage: inputError,
        photoCount: input.photos.length,
      );
      
      state = ValidationError(inputError);
      return;
    }

    final rateLimitResult = await ValidationRateLimiter.canAttempt();
    if (!rateLimitResult.allowed) {
      final remainingDaily = await ValidationRateLimiter.getRemainingDailyAttempts();
      final usedDaily = ValidationRateLimiter.maxDailyAttempts - remainingDaily;
      
      AnalyticsService.instance.logRateLimitReached(
        limitType: rateLimitResult.message.contains('hora') ? 'hourly' : 'daily',
        attemptsUsed: usedDaily,
        maxAttempts: ValidationRateLimiter.maxDailyAttempts,
      );
      
      state = ValidationError(rateLimitResult.message);
      return;
    }

    state = const ValidationLoading();
    await ValidationRateLimiter.recordAttempt();

    try {
      final result = await _repository.validateSummary(
        bookTitle: input.bookTitle,
        author: input.author,
        photos: input.photos,
      );

      state = ValidationSuccess(result);
    } catch (e, stackTrace) {
      AppLogger.error('Validation failed', e, stackTrace);
      
      final errorType = e.toString().contains('network') || e.toString().contains('SocketException')
          ? 'network'
          : 'api_error';
      
      AnalyticsService.instance.logValidationError(
        errorType: errorType,
        errorMessage: e.toString(),
        photoCount: input.photos.length,
      );
      
      state = ValidationError('Error al validar el resumen: ${e.toString()}');
    }
  }

  String? _validateInput(ValidationInput input) {
    if (input.photos.isEmpty) {
      return 'Debes agregar al menos una foto de tu resumen';
    }

    if (input.bookTitle.trim().isEmpty) {
      return 'El título del libro es requerido';
    }

    return null;
  }

  void reset() {
    state = const ValidationInitial();
  }
}
