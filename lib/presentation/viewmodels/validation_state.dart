import 'dart:io';
import '../../data/models/summary_analysis_response.dart';

sealed class ValidationState {
  const ValidationState();
}

class ValidationInitial extends ValidationState {
  const ValidationInitial();
}

class ValidationLoading extends ValidationState {
  const ValidationLoading();
}

class ValidationSuccess extends ValidationState {
  final SummaryAnalysisResponse result;

  const ValidationSuccess(this.result);
}

class ValidationError extends ValidationState {
  final String message;

  const ValidationError(this.message);
}

class ValidationInput {
  final List<File> photos;
  final String bookTitle;
  final String? author;

  const ValidationInput({
    required this.photos,
    required this.bookTitle,
    this.author,
  });
}
