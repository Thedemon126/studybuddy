import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';

/// Validates and updates an existing note's title and content.
class UpdateNote {
  const UpdateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final titleError = NoteValidators.validateTitle(title);
    if (titleError != null) throw ValidationFailure(titleError);

    final contentError = NoteValidators.validateContent(content);
    if (contentError != null) throw ValidationFailure(contentError);

    return _repository.updateNote(
      subjectId: subjectId,
      noteId: noteId,
      title: title.trim(),
      content: content,
    );
  }
}
