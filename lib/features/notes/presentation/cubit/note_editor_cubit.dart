import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

/// Manages loading, dirty tracking, saving, and deleting a note.
class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  String _initialTitle = '';
  String _initialContent = '';

  /// Initializes the editor for creating a new note or editing [noteId].
  Future<void> start({required String subjectId, String? noteId}) async {
    if (noteId == null) {
      _initialTitle = '';
      _initialContent = '';
      emit(const NoteEditorState(status: NoteEditorStatus.ready));
      return;
    }

    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      _initialTitle = note.title;
      _initialContent = note.content;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.ready,
          note: note,
          isDirty: false,
        ),
      );
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Updates dirty tracking whenever the title or content text changes.
  void onChanged({required String title, required String content}) {
    final dirty = title != _initialTitle || content != _initialContent;
    if (dirty == state.isDirty) return;
    emit(state.copyWith(isDirty: dirty));
  }

  /// Creates or updates the note and emits `saved` or a failure state.
  Future<void> save({
    required String subjectId,
    String? noteId,
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      if (noteId == null) {
        await _createNote(subjectId: subjectId, title: title, content: content);
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      _initialTitle = title.trim();
      _initialContent = content;
      emit(state.copyWith(status: NoteEditorStatus.saved, isDirty: false));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Deletes the note currently open in edit mode.
  Future<void> delete({
    required String subjectId,
    required String noteId,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted, isDirty: false));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
