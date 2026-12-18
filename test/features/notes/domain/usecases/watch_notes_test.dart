import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late WatchNotes useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = WatchNotes(repository);
  });

  test('emits notes stream for given subjectId', () {
    const note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'TCP vs UDP',
      content: 'Transport layer overview',
    );
    when(() => repository.watchNotes('sub-1'))
        .thenAnswer((_) => Stream.value([note]));

    expect(useCase('sub-1'), emits([note]));
  });

  test('propagates stream failure from repository', () {
    when(
      () => repository.watchNotes('sub-1'),
    ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));

    expect(useCase('sub-1'), emitsError(isA<NetworkFailure>()));
  });
}
