import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

/// Manages the live list of notes for one subject and subject menu actions.
class NotesCubit extends Cubit<NotesState> {
  NotesCubit(
    this._watchNotes,
    this._watchSubjects,
    this._renameSubject,
    this._deleteSubject,
  ) : super(const NotesState());

  final WatchNotes _watchNotes;
  final WatchSubjects _watchSubjects;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;

  StreamSubscription<List<Note>>? _notesSubscription;
  StreamSubscription<List<Subject>>? _subjectsSubscription;

  /// Starts streaming notes for [subjectId] and resolves [subject] if omitted.
  Future<void> start(String subjectId, {Subject? initialSubject}) async {
    await _notesSubscription?.cancel();
    await _subjectsSubscription?.cancel();
    if (isClosed) return;

    emit(state.copyWith(status: NotesStatus.loading, subject: initialSubject));

    if (initialSubject == null) {
      _subjectsSubscription = _watchSubjects().listen(
        (subjects) {
          if (isClosed) return;
          for (final subject in subjects) {
            if (subject.id == subjectId) {
              emit(state.copyWith(subject: subject));
              return;
            }
          }
        },
        onError: (_) {
          // Ignore subject metadata lookup errors; notes stream handles errors.
        },
      );
    }

    _notesSubscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: NotesStatus.success,
            notes: notes,
            hasLoaded: true,
          ),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Unable to load notes. Try again.';
        emit(
          state.copyWith(status: NotesStatus.failure, errorMessage: message),
        );
      },
    );
  }

  /// Renames the current subject. Returns `true` on success.
  Future<bool> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _renameSubject(subjectId: subjectId, name: name);
      if (!isClosed && state.subject != null) {
        emit(
          state.copyWith(
            status: NotesStatus.success,
            subject: Subject(
              id: state.subject!.id,
              name: name.trim(),
              colorValue: state.subject!.colorValue,
              createdAt: state.subject!.createdAt,
            ),
          ),
        );
      }
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: NotesStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return false;
    }
  }

  /// Deletes the current subject and all of its notes.
  Future<void> deleteSubject(String subjectId) async {
    try {
      await _deleteSubject(subjectId);
      if (!isClosed) {
        emit(state.copyWith(status: NotesStatus.subjectDeleted));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: NotesStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _notesSubscription?.cancel();
    await _subjectsSubscription?.cancel();
    return super.close();
  }
}
