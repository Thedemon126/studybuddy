import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late CreateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = CreateNote(repository);
  });

  test('trims title and delegates creation to repository', () async {
    when(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'OSI Model',
        content: '7 layers',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 'sub-1',
      title: '  OSI Model  ',
      content: '7 layers',
    );

    verify(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'OSI Model',
        content: '7 layers',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when title is empty', () async {
    await expectLater(
      useCase(subjectId: 'sub-1', title: '   ', content: 'Body'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });

  test('throws ValidationFailure when content exceeds 20000 chars', () async {
    await expectLater(
      useCase(subjectId: 'sub-1', title: 'Valid', content: 'x' * 20001),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });

  test('propagates repository failure', () async {
    when(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'OSI',
        content: 'Layers',
      ),
    ).thenThrow(const NetworkFailure('No connection.'));

    await expectLater(
      useCase(subjectId: 'sub-1', title: 'OSI', content: 'Layers'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
