import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates and persists an AI summary for a note.
class SummarizeNote {
  const SummarizeNote(this._studyAiRepository, this._notesRepository);

  final StudyAiRepository _studyAiRepository;
  final NotesRepository _notesRepository;

  Future<String> call(Note note) async {
    final summary = await _studyAiRepository.summarize(note);
    final normalized = summary.trim();
    if (normalized.isEmpty) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
    await _notesRepository.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: normalized,
    );
    return normalized;
  }
}
