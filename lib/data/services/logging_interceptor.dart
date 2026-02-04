import 'package:dio/dio.dart';
import '../../core/utils/app_logger.dart';

/// Dio interceptor for logging all HTTP requests and responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.api(
      options.method,
      options.path,
      data: {
        'headers': options.headers,
        'queryParams': options.queryParameters,
        if (options.data != null && options.data is! FormData) 'data': options.data,
      },
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.api(
      response.requestOptions.method,
      response.requestOptions.path,
      statusCode: response.statusCode,
      data: response.data,
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      'API Error: ${err.requestOptions.method} ${err.requestOptions.path}',
      err,
      err.stackTrace,
    );
    super.onError(err, handler);
  }
}
