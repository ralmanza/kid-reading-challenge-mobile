import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/app_logger.dart';
import '../../data/models/summary_analysis_response.dart';
import '../../data/repositories/summary_repository.dart';
import '../../data/services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final summaryRepositoryProvider = Provider<SummaryRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SummaryRepository(apiService);
});

class ValidationState {
  final bool isLoading;
  final SummaryAnalysisResponse? result;

  ValidationState({
    this.isLoading = false,
    this.result,
  });

  ValidationState copyWith({
    bool? isLoading,
    SummaryAnalysisResponse? result,
  }) {
    return ValidationState(
      isLoading: isLoading ?? this.isLoading,
      result: result ?? this.result,
    );
  }
}

class ValidationNotifier extends StateNotifier<ValidationState> {
  final SummaryRepository _repository;
  String? _lastError;

  ValidationNotifier(this._repository) : super(ValidationState());

  String? get lastError => _lastError;

  Future<void> validateSummary({
    required String bookTitle,
    String? author,
    required List<File> photos,
  }) async {
    _lastError = null;
    state = state.copyWith(isLoading: true);

    try {
      final result = await _repository.validateSummary(
        bookTitle: bookTitle,
        author: author,
        photos: photos,
      );

      state = state.copyWith(isLoading: false, result: result);
    } catch (e, stackTrace) {
      _lastError = e.toString();
      state = state.copyWith(isLoading: false);
      AppLogger.error('Validation failed', e, stackTrace);
    }
  }

  void reset() {
    _lastError = null;
    state = ValidationState();
  }
}

final validationProvider =
    StateNotifierProvider<ValidationNotifier, ValidationState>((ref) {
  final repository = ref.watch(summaryRepositoryProvider);
  return ValidationNotifier(repository);
});
