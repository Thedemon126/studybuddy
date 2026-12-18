/// Pure-Dart validation helpers and limits for notes.
abstract final class NoteValidators {
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  /// Validates a note title (1 to 80 characters after trimming).
  static String? validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return 'Title is required';
    if (trimmed.length > maxTitleLength) {
      return 'Title must be at most $maxTitleLength characters';
    }
    return null;
  }

  /// Validates note content length (0 to 20,000 characters).
  static String? validateContent(String content) {
    if (content.length > maxContentLength) {
      return 'Content must be at most $maxContentLength characters';
    }
    return null;
  }
}
