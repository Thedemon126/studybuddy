import 'package:studybuddy/features/notes/domain/entities/note.dart';

/// Contract for AI-powered study tools.
abstract interface class StudyAiRepository {
  /// Generates a short bullet-point summary for [note].
  Future<String> summarize(Note note);
}
