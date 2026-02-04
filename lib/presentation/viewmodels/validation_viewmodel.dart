import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/app_logger.dart';
import '../../data/repositories/summary_repository.dart';
import 'validation_state.dart';

class ValidationViewModel extends StateNotifier<ValidationState> {
  final SummaryRepository _repository;

  ValidationViewModel(this._repository) : super(const ValidationInitial());

  Future<void> validateSummary(ValidationInput input) async {
    final validationError = _validateInput(input);
    if (validationError != null) {
      state = ValidationError(validationError);
      return;
    }

    state = const ValidationLoading();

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
