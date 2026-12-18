import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late UpdateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = UpdateNote(repository);
  });

  test('trims title and delegates update to repository', () async {
    when(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'n-1',
        title: 'Updated',
        content: 'New content',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 'sub-1',
      noteId: 'n-1',
      title: '  Updated  ',
      content: 'New content',
    );

    verify(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'n-1',
        title: 'Updated',
        content: 'New content',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when title is invalid', () async {
    await expectLater(
      useCase(subjectId: 'sub-1', noteId: 'n-1', title: 'a' * 81, content: ''),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });

  test('throws ValidationFailure when content exceeds 20000 chars', () async {
    await expectLater(
      useCase(
        subjectId: 'sub-1',
        noteId: 'n-1',
        title: 'Valid',
        content: 'a' * 20001,
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('propagates repository failure', () async {
    when(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'n-1',
        title: 'Updated',
        content: 'Body',
      ),
    ).thenThrow(const NetworkFailure('No connection.'));

    await expectLater(
      useCase(
        subjectId: 'sub-1',
        noteId: 'n-1',
        title: 'Updated',
        content: 'Body',
      ),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
