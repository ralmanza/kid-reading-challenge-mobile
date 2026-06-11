import 'summary_analysis_response.dart';

class JobStatusResponse {
  final String jobId;
  final String status; // PENDING, COMPLETED, FAILED
  final SummaryAnalysisResponse? result;
  final String? errorMessage;

  JobStatusResponse({
    required this.jobId,
    required this.status,
    this.result,
    this.errorMessage,
  });

  factory JobStatusResponse.fromJson(Map<String, dynamic> json) {
    return JobStatusResponse(
      jobId: json['jobId'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      result: json['result'] != null
          ? SummaryAnalysisResponse.fromJson(json['result'] as Map<String, dynamic>)
          : null,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'status': status,
      'result': result?.toJson(),
      'errorMessage': errorMessage,
    };
  }
}
