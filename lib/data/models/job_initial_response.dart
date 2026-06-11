class JobInitialResponse {
  final String jobId;
  final String statusUrl;
  final String message;

  JobInitialResponse({
    required this.jobId,
    required this.statusUrl,
    required this.message,
  });

  factory JobInitialResponse.fromJson(Map<String, dynamic> json) {
    return JobInitialResponse(
      jobId: json['jobId'] as String? ?? '',
      statusUrl: json['statusUrl'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'statusUrl': statusUrl,
      'message': message,
    };
  }
}
