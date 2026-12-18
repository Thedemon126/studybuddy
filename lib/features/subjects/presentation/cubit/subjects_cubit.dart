import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

/// Manages the live list of subjects and subject CRUD actions.
class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._watchNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final WatchNotes _watchNotes;

  StreamSubscription<List<Subject>>? _subscription;

  /// Starts streaming the current user's subjects.
  Future<void> start() async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(state.copyWith(status: SubjectsStatus.loading));

    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: SubjectsStatus.success,
            subjects: subjects,
            hasLoaded: true,
          ),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Unable to load subjects. Try again.';
        emit(
          state.copyWith(status: SubjectsStatus.failure, errorMessage: message),
        );
      },
    );
  }

  /// Creates a new subject. Returns `true` on success.
  Future<bool> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      await _createSubject(name: name, colorValue: colorValue);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return false;
    }
  }

  /// Renames an existing subject. Returns `true` on success.
  Future<bool> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _renameSubject(subjectId: subjectId, name: name);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return false;
    }
  }

  /// Deletes a subject and all of its notes. Returns `true` on success.
  Future<bool> deleteSubject(String subjectId) async {
    try {
      await _deleteSubject(subjectId);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return false;
    }
  }

  /// Returns the current number of notes in [subjectId] for delete prompts.
  Future<int?> countNotes(String subjectId) async {
    try {
      final notes = await _watchNotes(subjectId).first;
      return notes.length;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
