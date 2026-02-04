import 'dart:io';
import '../../core/utils/app_logger.dart';
import '../models/summary_analysis_response.dart';
import '../services/api_service.dart';

class SummaryRepository {
  final ApiService _apiService;

  SummaryRepository(this._apiService);

  Future<SummaryAnalysisResponse> validateSummary({
    required String bookTitle,
    String? author,
    required List<File> photos,
  }) async {
    try {
      final responseJson = await _apiService.validateSummary(
        bookTitle: bookTitle,
        author: author,
        photos: photos,
      );

      return SummaryAnalysisResponse.fromJson(responseJson);
    } catch (e, stackTrace) {
      AppLogger.error('Repository validation failed', e, stackTrace);
      rethrow;
    }
  }
}
