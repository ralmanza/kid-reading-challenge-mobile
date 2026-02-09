import 'package:firebase_analytics/firebase_analytics.dart';
import '../utils/app_logger.dart';

/// Servicio centralizado para manejar todos los eventos de Firebase Analytics
/// 
/// Este servicio encapsula la lógica de tracking de eventos y proporciona
/// métodos específicos para cada evento que queremos registrar en la app.
/// Implementa el patrón Singleton para garantizar una única instancia.
class AnalyticsService {
  // Singleton pattern
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  static AnalyticsService get instance => _instance;

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Obtiene el observer para navegación (útil para tracking automático de screens)
  FirebaseAnalyticsObserver get observer {
    return FirebaseAnalyticsObserver(analytics: _analytics);
  }

  // ========== EVENTOS DE APLICACIÓN ==========

  /// Registra cuando la aplicación es abierta
  Future<void> logAppOpened() async {
    try {
      await _analytics.logEvent(
        name: 'app_opened',
        parameters: {
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: App opened event logged');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging app_opened event', e, stackTrace);
    }
  }

  // ========== EVENTOS DE SESIÓN DE LECTURA ==========

  /// Registra cuando se inicia una sesión de lectura
  /// 
  /// [bookTitle] - Título del libro
  /// [author] - Autor del libro (opcional)
  /// [photoCount] - Número de fotos agregadas
  Future<void> logReadingSessionStarted({
    required String bookTitle,
    String? author,
    required int photoCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'reading_session_started',
        parameters: {
          'book_title': bookTitle,
          if (author != null && author.isNotEmpty) 'author': author,
          'photo_count': photoCount,
          'has_author': (author != null && author.isNotEmpty) ? 1 : 0,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Reading session started for "$bookTitle"');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging reading_session_started', e, stackTrace);
    }
  }

  // ========== EVENTOS DE FOTOS ==========

  /// Registra cuando se agrega una foto
  /// 
  /// [source] - Origen de la foto: 'camera' o 'gallery'
  /// [currentPhotoCount] - Número actual de fotos después de agregar
  /// [maxPhotos] - Límite máximo de fotos permitidas
  Future<void> logPhotoAdded({
    required String source,
    required int currentPhotoCount,
    required int maxPhotos,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'photo_added',
        parameters: {
          'source': source,
          'current_count': currentPhotoCount,
          'max_photos': maxPhotos,
          'is_at_limit': currentPhotoCount >= maxPhotos ? 1 : 0,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Photo added from $source ($currentPhotoCount/$maxPhotos)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging photo_added', e, stackTrace);
    }
  }

  /// Registra cuando se elimina una foto
  /// 
  /// [remainingPhotoCount] - Número de fotos restantes después de eliminar
  Future<void> logPhotoRemoved({
    required int remainingPhotoCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'photo_removed',
        parameters: {
          'remaining_count': remainingPhotoCount,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Photo removed ($remainingPhotoCount remaining)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging photo_removed', e, stackTrace);
    }
  }

  // ========== EVENTOS DE VALIDACIÓN ==========

  /// Registra cuando se inicia el proceso de validación
  /// 
  /// [bookTitle] - Título del libro
  /// [author] - Autor del libro (opcional)
  /// [photoCount] - Número de fotos enviadas
  Future<void> logValidationStarted({
    required String bookTitle,
    String? author,
    required int photoCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'validation_started',
        parameters: {
          'book_title': bookTitle,
          if (author != null && author.isNotEmpty) 'author': author,
          'photo_count': photoCount,
          'has_title': bookTitle.isNotEmpty ? 1 : 0,
          'has_author': (author != null && author.isNotEmpty) ? 1 : 0,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Validation started for "$bookTitle" with $photoCount photos');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging validation_started', e, stackTrace);
    }
  }

  /// Registra el resultado final de la validación
  /// 
  /// [approved] - true si fue aprobado, false si fue reprobado
  /// [hasQuiz] - indica si hubo quiz
  /// [quizScore] - puntaje del quiz (opcional)
  /// [totalQuestions] - total de preguntas del quiz (opcional)
  /// [bookTitle] - título del libro
  /// [photoCount] - número de fotos usadas
  Future<void> logValidationResult({
    required bool approved,
    required bool hasQuiz,
    int? quizScore,
    int? totalQuestions,
    required String bookTitle,
    required int photoCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'validation_result',
        parameters: {
          'approved': approved ? 1 : 0,
          'has_quiz': hasQuiz ? 1 : 0,
          if (quizScore != null) 'quiz_score': quizScore,
          if (totalQuestions != null) 'total_questions': totalQuestions,
          'book_title': bookTitle,
          'photo_count': photoCount,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Validation result (approved: $approved, hasQuiz: $hasQuiz)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging validation_result', e, stackTrace);
    }
  }

  // ========== EVENTOS DE QUIZ ==========

  /// Registra cuando se abre el screen de preguntas
  /// 
  /// [questionCount] - Número de preguntas en el quiz
  Future<void> logQuizScreenOpened({
    required int questionCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'quiz_screen_opened',
        parameters: {
          'question_count': questionCount,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Quiz screen opened with $questionCount questions');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging quiz_screen_opened', e, stackTrace);
    }
  }

  /// Registra cuando se completa el quiz
  /// 
  /// [score] - Número de respuestas correctas
  /// [totalQuestions] - Total de preguntas
  /// [percentage] - Porcentaje obtenido
  /// [passed] - true si aprobó (>= 90%)
  /// [timeSpentSeconds] - Tiempo en segundos que tardó en completar
  Future<void> logQuizCompleted({
    required int score,
    required int totalQuestions,
    required double percentage,
    required bool passed,
    required int timeSpentSeconds,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'quiz_completed',
        parameters: {
          'score': score,
          'total_questions': totalQuestions,
          'percentage': percentage.round(),
          'passed': passed ? 1 : 0,
          'time_spent_seconds': timeSpentSeconds,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Quiz completed (score: $score/$totalQuestions, ${percentage.round()}%, time: ${timeSpentSeconds}s)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging quiz_completed', e, stackTrace);
    }
  }

  /// Registra cuando el usuario abandona el quiz sin completarlo
  /// 
  /// [currentQuestion] - Índice de la pregunta actual (0-indexed)
  /// [totalQuestions] - Total de preguntas
  /// [answeredCount] - Número de preguntas respondidas
  Future<void> logQuizAbandoned({
    required int currentQuestion,
    required int totalQuestions,
    required int answeredCount,
  }) async {
    try {
      final completionPercentage = totalQuestions > 0 
          ? ((answeredCount / totalQuestions) * 100).round() 
          : 0;
      
      await _analytics.logEvent(
        name: 'quiz_abandoned',
        parameters: {
          'current_question': currentQuestion + 1, // 1-indexed para analytics
          'total_questions': totalQuestions,
          'answered_count': answeredCount,
          'completion_percentage': completionPercentage,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Quiz abandoned at question ${currentQuestion + 1}/$totalQuestions');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging quiz_abandoned', e, stackTrace);
    }
  }

  /// Registra cuando se selecciona una respuesta en el quiz
  /// 
  /// [questionIndex] - Índice de la pregunta (0-indexed)
  /// [isCorrect] - true si la respuesta es correcta
  /// [timeToAnswerSeconds] - Tiempo en segundos que tardó en responder
  Future<void> logQuizAnswerSelected({
    required int questionIndex,
    required bool isCorrect,
    int? timeToAnswerSeconds,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'quiz_answer_selected',
        parameters: {
          'question_index': questionIndex + 1,
          'is_correct': isCorrect ? 1 : 0,
          if (timeToAnswerSeconds != null) 'time_to_answer_seconds': timeToAnswerSeconds,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Quiz answer selected (Q${questionIndex + 1}, correct: $isCorrect)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging quiz_answer_selected', e, stackTrace);
    }
  }

  // ========== EVENTOS DE ERRORES ==========

  /// Registra cuando ocurre un error en la validación
  /// 
  /// [errorType] - Tipo de error: 'network', 'rate_limit', 'api_error', 'validation_error'
  /// [errorMessage] - Mensaje de error (opcional)
  /// [photoCount] - Número de fotos que se intentaron validar
  Future<void> logValidationError({
    required String errorType,
    String? errorMessage,
    required int photoCount,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'validation_error',
        parameters: {
          'error_type': errorType,
          if (errorMessage != null) 'error_message': errorMessage,
          'photo_count': photoCount,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Validation error ($errorType)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging validation_error', e, stackTrace);
    }
  }

  /// Registra cuando se alcanza el límite de validaciones
  /// 
  /// [limitType] - Tipo de límite: 'daily' o 'hourly'
  /// [attemptsUsed] - Número de intentos usados
  /// [maxAttempts] - Máximo de intentos permitidos
  Future<void> logRateLimitReached({
    required String limitType,
    required int attemptsUsed,
    required int maxAttempts,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'rate_limit_reached',
        parameters: {
          'limit_type': limitType,
          'attempts_used': attemptsUsed,
          'max_attempts': maxAttempts,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Rate limit reached ($limitType: $attemptsUsed/$maxAttempts)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging rate_limit_reached', e, stackTrace);
    }
  }

  /// Registra cuando una imagen es rechazada por validación local
  /// 
  /// [reason] - Razón del rechazo: 'brightness', 'aspect_ratio', 'resolution'
  /// [source] - Origen de la imagen: 'camera' o 'gallery'
  Future<void> logImageRejected({
    required String reason,
    required String source,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'image_rejected',
        parameters: {
          'reason': reason,
          'source': source,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Analytics: Image rejected (reason: $reason, source: $source)');
    } catch (e, stackTrace) {
      AppLogger.error('Error logging image_rejected', e, stackTrace);
    }
  }

  // ========== MÉTODOS AUXILIARES ==========

  /// Establece el ID del usuario
  Future<void> setUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
      AppLogger.info('Analytics: User ID set');
    } catch (e, stackTrace) {
      AppLogger.error('Error setting user ID', e, stackTrace);
    }
  }

  /// Establece una propiedad de usuario personalizada
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
      AppLogger.info('Analytics: User property set ($name: $value)');
    } catch (e, stackTrace) {
      AppLogger.error('Error setting user property', e, stackTrace);
    }
  }
}
