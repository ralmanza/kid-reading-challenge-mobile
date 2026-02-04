class SummaryRequest {
  final String bookTitle;
  final String? author;
  final List<String> photoPaths;

  SummaryRequest({
    required this.bookTitle,
    this.author,
    required this.photoPaths,
  });

  Map<String, dynamic> toJson() {
    return {
      'bookTitle': bookTitle,
      if (author != null && author!.isNotEmpty) 'author': author,
      'photoPaths': photoPaths,
    };
  }
}
