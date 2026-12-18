import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

class MockWatchNotes extends Mock implements WatchNotes {}

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late MockWatchNotes watchNotes;
  late MockWatchSubjects watchSubjects;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;

  const subject = Subject(
    id: 'sub-1',
    name: 'Networks',
    colorValue: 0xFF3F51B5,
  );
  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Overview',
  );

  setUp(() {
    watchNotes = MockWatchNotes();
    watchSubjects = MockWatchSubjects();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
  });

  NotesCubit buildCubit() =>
      NotesCubit(watchNotes, watchSubjects, renameSubject, deleteSubject);

  blocTest<NotesCubit, NotesState>(
    'emits [loading, success] when notes stream emits with initialSubject',
    build: () {
      when(() => watchNotes('sub-1')).thenAnswer((_) => Stream.value([note]));
      return buildCubit();
    },
    act: (cubit) => cubit.start('sub-1', initialSubject: subject),
    expect: () => const [
      NotesState(status: NotesStatus.loading, subject: subject),
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        notes: [note],
        hasLoaded: true,
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, failure] when notes stream throws Failure',
    build: () {
      when(
        () => watchNotes('sub-1'),
      ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));
      return buildCubit();
    },
    act: (cubit) => cubit.start('sub-1', initialSubject: subject),
    expect: () => const [
      NotesState(status: NotesStatus.loading, subject: subject),
      NotesState(
        status: NotesStatus.failure,
        subject: subject,
        errorMessage: 'No connection.',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'renameSubject updates subject in state on success',
    build: () {
      when(() => watchNotes('sub-1')).thenAnswer((_) => Stream.value([note]));
      when(
        () => renameSubject(subjectId: 'sub-1', name: '  Computer Networks  '),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NotesState(
      status: NotesStatus.success,
      subject: subject,
      notes: [note],
      hasLoaded: true,
    ),
    act: (cubit) =>
        cubit.renameSubject(subjectId: 'sub-1', name: '  Computer Networks  '),
    expect: () => const [
      NotesState(
        status: NotesStatus.success,
        subject: Subject(
          id: 'sub-1',
          name: 'Computer Networks',
          colorValue: 0xFF3F51B5,
        ),
        notes: [note],
        hasLoaded: true,
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'deleteSubject emits subjectDeleted on success',
    build: () {
      when(() => deleteSubject('sub-1')).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NotesState(
      status: NotesStatus.success,
      subject: subject,
      hasLoaded: true,
    ),
    act: (cubit) => cubit.deleteSubject('sub-1'),
    expect: () => const [
      NotesState(
        status: NotesStatus.subjectDeleted,
        subject: subject,
        hasLoaded: true,
      ),
    ],
  );
}
