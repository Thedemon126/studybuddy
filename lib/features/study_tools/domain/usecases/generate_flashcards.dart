import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates a flashcard deck for a note.
class GenerateFlashcards {
  const GenerateFlashcards(this._studyAiRepository);

  final StudyAiRepository _studyAiRepository;

  Future<List<Flashcard>> call(Note note) async {
    return _studyAiRepository.generateFlashcards(note);
  }
}
