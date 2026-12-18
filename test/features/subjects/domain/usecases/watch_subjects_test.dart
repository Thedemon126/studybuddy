import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late WatchSubjects useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = WatchSubjects(repository);
  });

  test('emits subjects stream from repository', () async {
    const subject = Subject(
      id: 'sub-1',
      name: 'Networks',
      colorValue: 0xFF3F51B5,
    );
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value([subject]));

    expect(useCase(), emits([subject]));
  });

  test('propagates failure emitted by repository stream', () async {
    when(
      () => repository.watchSubjects(),
    ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));

    expect(useCase(), emitsError(isA<NetworkFailure>()));
  });
}
