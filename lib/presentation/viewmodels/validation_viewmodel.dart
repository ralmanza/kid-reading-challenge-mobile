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
  bool _isDisposed = false;

  ValidationViewModel(this._repository) : super(const ValidationInitial());

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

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
      final job = await _repository.validateSummary(
        bookTitle: input.bookTitle,
        author: input.author,
        photos: input.photos,
      );

      if (_isDisposed) return;

      // Inicia el proceso recursivo de polling cada 5 segundos
      _pollJobStatus(job.jobId, input.photos.length, 0);
    } catch (e, stackTrace) {
      AppLogger.error('Validation failed to start', e, stackTrace);
      
      final errorType = e.toString().contains('network') || e.toString().contains('SocketException')
          ? 'network'
          : 'api_error';
      
      AnalyticsService.instance.logValidationError(
        errorType: errorType,
        errorMessage: e.toString(),
        photoCount: input.photos.length,
      );
      
      state = ValidationError('Error al iniciar la validación: ${e.toString()}');
    }
  }

  Future<void> _pollJobStatus(String jobId, int photoCount, int attempt) async {
    if (_isDisposed) return;

    const maxAttempts = 30;
    if (attempt >= maxAttempts) {
      AppLogger.warning('Job polling timed out', {
        'jobId': jobId,
        'attempts': attempt,
      });
      state = const ValidationError(
        'El análisis del resumen está tardando más de lo esperado. Por favor, intenta de nuevo.',
      );
      return;
    }

    try {
      await Future.delayed(const Duration(seconds: 8));
      if (_isDisposed) return;

      final jobStatus = await _repository.getJobStatus(jobId);
      if (_isDisposed) return;

      switch (jobStatus.status) {
        case 'COMPLETED':
          if (jobStatus.result != null) {
            state = ValidationSuccess(jobStatus.result!);
          } else {
            state = const ValidationError('Error: El análisis se completó pero no devolvió resultados.');
          }
          break;
        case 'FAILED':
          AppLogger.error('Job status is FAILED', jobStatus.errorMessage);
          AnalyticsService.instance.logValidationError(
            errorType: 'job_failed',
            errorMessage: jobStatus.errorMessage ?? 'Job failed on backend',
            photoCount: photoCount,
          );
          state = const ValidationError('Error al procesar el resumen. Por favor, intenta de nuevo.');
          break;
        case 'PENDING':
        default:
          _pollJobStatus(jobId, photoCount, attempt + 1);
          break;
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error in job status polling', e, stackTrace);

      _pollJobStatus(jobId, photoCount, attempt + 1);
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
