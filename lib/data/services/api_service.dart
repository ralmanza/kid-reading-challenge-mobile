import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/api_constants.dart';
import '../../core/utils/app_logger.dart';
import 'logging_interceptor.dart';
import 'performance_interceptor.dart';

class ApiService {
  final Dio _dio;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.baseUrl,
            connectTimeout: AppConfig.apiTimeout,
            receiveTimeout: AppConfig.apiTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-API-KEY': AppConfig.apiKey,
            },
          ),
        ) {
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      PerformanceInterceptor(),
    ]);

    AppLogger.info('ApiService initialized', {
      'baseUrl': AppConfig.baseUrl,
      'timeout': AppConfig.apiTimeoutSeconds,
    });
  }

  Future<void> wakeUpServer() async {
    try {
      await _dio.get(ApiConstants.healthEndpoint);
    } on DioException catch (e) {
      AppLogger.error('Wake up server failed', e, e.stackTrace);
    }
  }

  Future<Map<String, dynamic>> validateSummary({
    required String bookTitle,
    String? author,
    required List<File> photos,
  }) async {
    try {
      final formData = FormData();

      formData.fields.add(MapEntry('title', bookTitle));
      if (author != null && author.isNotEmpty) {
        formData.fields.add(MapEntry('author', author));
      }

      for (int i = 0; i < photos.length; i++) {
        final file = await MultipartFile.fromFile(
          photos[i].path,
          filename: 'photo_$i.jpg',
        );
        formData.files.add(MapEntry('images', file));
      }

      final response = await _dio.post(
        ApiConstants.analyzeSummaryEndpoint,
        data: formData,
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.error('validateSummary failed', e, e.stackTrace);
      throw _handleError(e);
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in validateSummary', e, stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getJobStatus(String jobId) async {
    try {
      final response = await _dio.get(
        ApiConstants.jobStatusEndpoint(jobId),
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.error('getJobStatus failed', e, e.stackTrace);
      throw _handleError(e);
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in getJobStatus', e, stackTrace);
      rethrow;
    }
  }

  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado. Intenta de nuevo.';
      case DioExceptionType.badResponse:
        return 'Error del servidor (${e.response?.statusCode})';
      case DioExceptionType.cancel:
        return 'Solicitud cancelada';
      default:
        return 'Error de conexión. Verifica tu internet.';
    }
  }
}
