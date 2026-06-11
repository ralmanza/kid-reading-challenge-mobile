import 'dart:io';
import '../../core/utils/app_logger.dart';
import '../models/job_initial_response.dart';
import '../models/job_status_response.dart';
import '../services/api_service.dart';

class SummaryRepository {
  final ApiService _apiService;

  SummaryRepository(this._apiService);

  Future<JobInitialResponse> validateSummary({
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

      return JobInitialResponse.fromJson(responseJson);
    } catch (e, stackTrace) {
      AppLogger.error('Repository validation failed', e, stackTrace);
      rethrow;
    }
  }

  Future<JobStatusResponse> getJobStatus(String jobId) async {
    try {
      final responseJson = await _apiService.getJobStatus(jobId);
      return JobStatusResponse.fromJson(responseJson);
    } catch (e, stackTrace) {
      AppLogger.error('Repository getJobStatus failed', e, stackTrace);
      rethrow;
    }
  }
}
