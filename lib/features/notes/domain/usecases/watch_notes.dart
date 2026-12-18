import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';

/// Streams notes for a subject ordered by last-edited time descending.
class WatchNotes {
  const WatchNotes(this._repository);

  final NotesRepository _repository;

  Stream<List<Note>> call(String subjectId) =>
      _repository.watchNotes(subjectId);
}
