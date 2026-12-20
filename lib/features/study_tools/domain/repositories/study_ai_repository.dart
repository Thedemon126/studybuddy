import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

/// Contract for AI-powered study tools.
abstract interface class StudyAiRepository {
  /// Generates a short bullet-point summary for [note].
  Future<String> summarize(Note note);

  /// Generates a five-question multiple-choice quiz for [note].
  Future<List<QuizQuestion>> generateQuiz(Note note);
}
