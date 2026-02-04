import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/summary_repository.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final summaryRepositoryProvider = Provider<SummaryRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SummaryRepository(apiService);
});
