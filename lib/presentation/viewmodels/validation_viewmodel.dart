import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/image_validator.dart';
import '../../core/services/validation_rate_limiter.dart';
import '../../core/utils/app_logger.dart';
import '../../data/repositories/summary_repository.dart';
import 'validation_state.dart';

class ValidationViewModel extends StateNotifier<ValidationState> {
  final SummaryRepository _repository;

  ValidationViewModel(this._repository) : super(const ValidationInitial());

  Future<void> validateSummary(ValidationInput input) async {
    // 1. Validación básica de input
    final inputError = _validateInput(input);
    if (inputError != null) {
      state = ValidationError(inputError);
      return;
    }

    // 2. Verificar límite de intentos (Rate Limiting)
    final rateLimitResult = await ValidationRateLimiter.canAttempt();
    if (!rateLimitResult.allowed) {
      state = ValidationError(rateLimitResult.message);
      return;
    }

    // 3. Validar que las imágenes parezcan documentos
    state = const ValidationLoading();
    
    final imageValidationResult = await ImageValidator.validateMultiple(
      input.photos,
    );
    
    if (!imageValidationResult.isValid) {
      state = ValidationError(imageValidationResult.message);
      return;
    }

    // 4. Registrar intento
    await ValidationRateLimiter.recordAttempt();

    // 5. Proceder con validación en el backend
    try {
      final result = await _repository.validateSummary(
        bookTitle: input.bookTitle,
        author: input.author,
        photos: input.photos,
      );

      state = ValidationSuccess(result);
    } catch (e, stackTrace) {
      AppLogger.error('Validation failed', e, stackTrace);
      state = ValidationError('Error al validar el resumen. Intenta de nuevo.');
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
