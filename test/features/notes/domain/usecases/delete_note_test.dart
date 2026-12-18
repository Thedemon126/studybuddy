import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late DeleteNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = DeleteNote(repository);
  });

  test('delegates deletion to repository', () async {
    when(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'n-1'))
        .thenAnswer((_) async {});

    await useCase(subjectId: 'sub-1', noteId: 'n-1');

    verify(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'n-1'))
        .called(1);
  });

  test('propagates repository failure', () async {
    when(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'n-1'))
        .thenThrow(const NetworkFailure('No connection.'));

    await expectLater(
      useCase(subjectId: 'sub-1', noteId: 'n-1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
