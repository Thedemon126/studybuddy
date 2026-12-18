import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = RenameSubject(repository);
  });

  test('trims name and calls repository.renameSubject', () async {
    when(
      () =>
          repository.renameSubject(subjectId: 'sub-1', name: 'Linear Algebra'),
    ).thenAnswer((_) async {});

    await useCase(subjectId: 'sub-1', name: '  Linear Algebra  ');

    verify(
      () =>
          repository.renameSubject(subjectId: 'sub-1', name: 'Linear Algebra'),
    ).called(1);
  });

  test('throws ValidationFailure for blank name', () async {
    await expectLater(
      useCase(subjectId: 'sub-1', name: ''),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    );
  });

  test('propagates repository failure', () async {
    when(() => repository.renameSubject(subjectId: 'sub-1', name: 'Physics'))
        .thenThrow(const NetworkFailure('No connection.'));

    await expectLater(
      useCase(subjectId: 'sub-1', name: 'Physics'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
