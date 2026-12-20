import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates a multiple-choice quiz for a note.
class GenerateQuiz {
  const GenerateQuiz(this._studyAiRepository);

  final StudyAiRepository _studyAiRepository;

  Future<List<QuizQuestion>> call(Note note) async {
    return _studyAiRepository.generateQuiz(note);
  }
}
