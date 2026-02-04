import 'suggested_question.dart';

/// Respuesta completa del análisis de resumen desde la API
class SummaryAnalysisResponse {
  // Información del libro
  final String bookTitle;
  final String? bookAuthor;

  // Validación básica
  final bool valid;
  final int confidence;
  final String summaryQuality;

  // Verificación de lectura
  final bool readingVerified;
  final int comprehensionLevel;

  // Detección de contenido
  final String contentTypeDetected;
  final bool titleMatch;

  // Análisis de plagio
  final String plagiarismRisk;
  final List<String> plagiarismIndicators;

  // Feedback
  final List<String> feedbackForParents;
  final List<String> feedbackForChild;

  // Fortalezas y áreas de mejora
  final List<String> strengths;
  final List<String> areasToImprove;

  // Preguntas sugeridas
  final List<SuggestedQuestion> suggestedQuestions;

  // Revisión manual
  final bool requiresManualReview;

  SummaryAnalysisResponse({
    required this.bookTitle,
    this.bookAuthor,
    required this.valid,
    required this.confidence,
    required this.summaryQuality,
    required this.readingVerified,
    required this.comprehensionLevel,
    required this.contentTypeDetected,
    required this.titleMatch,
    required this.plagiarismRisk,
    required this.plagiarismIndicators,
    required this.feedbackForParents,
    required this.feedbackForChild,
    required this.strengths,
    required this.areasToImprove,
    required this.suggestedQuestions,
    required this.requiresManualReview,
  });

  factory SummaryAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return SummaryAnalysisResponse(
      bookTitle: json['bookTitle'] as String? ?? 'Sin título',
      bookAuthor: json['bookAuthor'] as String?,
      valid: json['valid'] as bool? ?? false,
      confidence: json['confidence'] as int? ?? 0,
      summaryQuality: json['summaryQuality'] as String? ?? 'FAIR',
      readingVerified: json['readingVerified'] as bool? ?? false,
      comprehensionLevel: json['comprehensionLevel'] as int? ?? 0,
      contentTypeDetected: json['contentTypeDetected'] as String? ?? 'UNKNOWN',
      titleMatch: json['titleMatch'] as bool? ?? false,
      plagiarismRisk: json['plagiarismRisk'] as String? ?? 'NONE',
      plagiarismIndicators: (json['plagiarismIndicators'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      feedbackForParents: (json['feedbackForParents'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      feedbackForChild: (json['feedbackForChild'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      strengths: (json['strengths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      areasToImprove: (json['areasToImprove'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      suggestedQuestions: (json['suggestedQuestions'] as List<dynamic>?)
              ?.map((e) => SuggestedQuestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      requiresManualReview: json['requiresManualReview'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'valid': valid,
      'confidence': confidence,
      'summaryQuality': summaryQuality,
      'readingVerified': readingVerified,
      'comprehensionLevel': comprehensionLevel,
      'contentTypeDetected': contentTypeDetected,
      'titleMatch': titleMatch,
      'plagiarismRisk': plagiarismRisk,
      'plagiarismIndicators': plagiarismIndicators,
      'feedbackForParents': feedbackForParents,
      'feedbackForChild': feedbackForChild,
      'strengths': strengths,
      'areasToImprove': areasToImprove,
      'suggestedQuestions': suggestedQuestions.map((q) => q.toJson()).toList(),
      'requiresManualReview': requiresManualReview,
    };
  }
}
