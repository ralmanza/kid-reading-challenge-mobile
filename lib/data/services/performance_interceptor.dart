import 'package:dio/dio.dart';
import '../../core/utils/app_logger.dart';

/// Dio interceptor for tracking API performance metrics
class PerformanceInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Store request start time in extras
    options.extra['request_start_time'] = DateTime.now();
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logPerformance(response.requestOptions);
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logPerformance(err.requestOptions);
    super.onError(err, handler);
  }

  void _logPerformance(RequestOptions options) {
    final startTime = options.extra['request_start_time'] as DateTime?;
    if (startTime != null) {
      final duration = DateTime.now().difference(startTime);
      AppLogger.performance(
        'API ${options.method} ${options.path}',
        duration,
      );
    }
  }
}
