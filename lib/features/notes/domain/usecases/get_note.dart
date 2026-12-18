import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';

/// Loads a single note by id. Throws `NotFoundFailure` if it does not exist.
class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({
    required String subjectId,
    required String noteId,
  }) async => _repository.getNote(subjectId: subjectId, noteId: noteId);
}
