import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/data_providers.dart';
import '../viewmodels/validation_state.dart';
import '../viewmodels/validation_viewmodel.dart';

final validationViewModelProvider =
    StateNotifierProvider<ValidationViewModel, ValidationState>((ref) {
  final repository = ref.watch(summaryRepositoryProvider);
  return ValidationViewModel(repository);
});
