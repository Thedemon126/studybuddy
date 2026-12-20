import 'package:studybuddy/features/notes/domain/entities/note.dart';

/// Contract for persisting and streaming notes inside a subject.
abstract interface class NotesRepository {
  Stream<List<Note>> watchNotes(String subjectId);

  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});
}
