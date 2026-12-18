/// Pure-Dart validation helpers and fixed color palette for subjects.
abstract final class SubjectValidators {
  static const int maxNameLength = 40;

  /// Fixed palette of 8 ARGB color values allowed for subjects.
  static const List<int> palette = [
    0xFF3F51B5, // Indigo
    0xFF2196F3, // Blue
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF795548, // Brown
  ];

  /// Validates a subject name (1 to 40 characters after trimming).
  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Subject name is required';
    if (trimmed.length > maxNameLength) {
      return 'Subject name must be at most $maxNameLength characters';
    }
    return null;
  }

  /// Validates that [colorValue] belongs to the fixed 8-color [palette].
  static String? validateColor(int colorValue) {
    if (!palette.contains(colorValue)) {
      return 'Choose a color from the palette';
    }
    return null;
  }
}
