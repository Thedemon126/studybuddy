import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit buildCubit() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  blocTest<NoteEditorCubit, NoteEditorState>(
    'start without noteId emits ready immediately',
    build: buildCubit,
    act: (cubit) => cubit.start(subjectId: 'sub-1'),
    expect: () => const [NoteEditorState(status: NoteEditorStatus.ready)],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'start with noteId emits [loading, ready] with loaded note',
    build: () {
      when(() => getNote(subjectId: 'sub-1', noteId: 'n-1'))
          .thenAnswer((_) async => note);
      return buildCubit();
    },
    act: (cubit) => cubit.start(subjectId: 'sub-1', noteId: 'n-1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(status: NoteEditorStatus.ready, note: note),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'start with deleted note emits [loading, notFound]',
    build: () {
      when(() => getNote(subjectId: 'sub-1', noteId: 'missing'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      return buildCubit();
    },
    act: (cubit) => cubit.start(subjectId: 'sub-1', noteId: 'missing'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(
        status: NoteEditorStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save creates new note and emits [saving, saved]',
    build: () {
      when(
        () => createNote(
          subjectId: 'sub-1',
          title: 'DNS',
          content: 'Domain names',
        ),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, isDirty: true),
    act: (cubit) =>
        cubit.save(subjectId: 'sub-1', title: 'DNS', content: 'Domain names'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, isDirty: true),
      NoteEditorState(status: NoteEditorStatus.saved, isDirty: false),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save updates existing note and emits [saving, saved]',
    build: () {
      when(
        () => updateNote(
          subjectId: 'sub-1',
          noteId: 'n-1',
          title: 'TCP v2',
          content: 'Updated',
        ),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NoteEditorState(
      status: NoteEditorStatus.ready,
      note: note,
      isDirty: true,
    ),
    act: (cubit) => cubit.save(
      subjectId: 'sub-1',
      noteId: 'n-1',
      title: 'TCP v2',
      content: 'Updated',
    ),
    expect: () => const [
      NoteEditorState(
        status: NoteEditorStatus.saving,
        note: note,
        isDirty: true,
      ),
      NoteEditorState(
        status: NoteEditorStatus.saved,
        note: note,
        isDirty: false,
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save emits [saving, failure] on ValidationFailure',
    build: () {
      when(() => createNote(subjectId: 'sub-1', title: '', content: 'Body'))
          .thenThrow(const ValidationFailure('Title is required'));
      return buildCubit();
    },
    act: (cubit) => cubit.save(subjectId: 'sub-1', title: '', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'Title is required',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save emits [saving, failure] on NetworkFailure',
    build: () {
      when(
        () => createNote(subjectId: 'sub-1', title: 'Valid', content: 'Body'),
      ).thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    act: (cubit) =>
        cubit.save(subjectId: 'sub-1', title: 'Valid', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'delete emits [saving, deleted] on success',
    build: () {
      when(() => deleteNote(subjectId: 'sub-1', noteId: 'n-1'))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.delete(subjectId: 'sub-1', noteId: 'n-1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(status: NoteEditorStatus.deleted, note: note),
    ],
  );
}
