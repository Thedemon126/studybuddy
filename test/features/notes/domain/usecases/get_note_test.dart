import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late GetNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = GetNote(repository);
  });

  test('returns note from repository', () async {
    const note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'TCP',
      content: 'Connection oriented',
    );
    when(() => repository.getNote(subjectId: 'sub-1', noteId: 'n-1'))
        .thenAnswer((_) async => note);

    final result = await useCase(subjectId: 'sub-1', noteId: 'n-1');

    expect(result, note);
  });

  test('propagates NotFoundFailure when note does not exist', () async {
    when(() => repository.getNote(subjectId: 'sub-1', noteId: 'missing'))
        .thenThrow(const NotFoundFailure('This note was deleted'));

    await expectLater(
      useCase(subjectId: 'sub-1', noteId: 'missing'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
