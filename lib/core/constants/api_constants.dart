class ApiConstants {
  static const String analyzeSummaryEndpoint = '/api/summaries/image-analysis';
  static const String healthEndpoint = '/api/health';
  static String jobStatusEndpoint(String jobId) => '/api/summaries/jobs/$jobId';
}
