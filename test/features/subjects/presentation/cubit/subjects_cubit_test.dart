import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockWatchNotes extends Mock implements WatchNotes {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockWatchNotes watchNotes;

  const subject = Subject(
    id: 'sub-1',
    name: 'Networks',
    colorValue: 0xFF3F51B5,
  );

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    watchNotes = MockWatchNotes();
  });

  SubjectsCubit buildCubit() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    deleteSubject,
    watchNotes,
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'emits [loading, success] when subjects stream emits a list',
    build: () {
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
      return buildCubit();
    },
    act: (cubit) => cubit.start(),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [subject],
        hasLoaded: true,
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'emits [loading, failure] when subjects stream emits a Failure',
    build: () {
      when(
        () => watchSubjects(),
      ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));
      return buildCubit();
    },
    act: (cubit) => cubit.start(),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'createSubject emits failure when use case throws Failure',
    build: () {
      when(() => createSubject(name: 'Bad', colorValue: 0))
          .thenThrow(const ValidationFailure('Invalid color'));
      return buildCubit();
    },
    act: (cubit) async {
      final ok = await cubit.createSubject(name: 'Bad', colorValue: 0);
      expect(ok, isFalse);
    },
    expect: () => const [
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'Invalid color',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'renameSubject returns true on success and delegates to use case',
    build: () {
      when(() => renameSubject(subjectId: 'sub-1', name: 'OS'))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    act: (cubit) async {
      final ok = await cubit.renameSubject(subjectId: 'sub-1', name: 'OS');
      expect(ok, isTrue);
    },
    verify: (_) {
      verify(() => renameSubject(subjectId: 'sub-1', name: 'OS')).called(1);
    },
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'deleteSubject emits failure when use case throws Failure',
    build: () {
      when(() => deleteSubject('sub-1'))
          .thenThrow(const NetworkFailure('No connection.'));
      return buildCubit();
    },
    act: (cubit) async {
      final ok = await cubit.deleteSubject('sub-1');
      expect(ok, isFalse);
    },
    expect: () => const [
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    ],
  );

  test('countNotes returns number of notes from first stream event', () async {
    const note = Note(id: 'n-1', subjectId: 'sub-1', title: 'T', content: 'C');
    when(() => watchNotes('sub-1')).thenAnswer((_) => Stream.value([note]));
    final cubit = buildCubit();

    final count = await cubit.countNotes('sub-1');

    expect(count, 1);
    await cubit.close();
  });

  test('countNotes returns null when stream fails', () async {
    when(() => watchNotes('sub-1'))
        .thenAnswer((_) => Stream.error(const NetworkFailure('Offline')));
    final cubit = buildCubit();

    final count = await cubit.countNotes('sub-1');

    expect(count, isNull);
    await cubit.close();
  });
}
