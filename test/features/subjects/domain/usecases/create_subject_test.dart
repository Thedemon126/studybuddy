import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject useCase;
  final validColor = SubjectValidators.palette.first;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = CreateSubject(repository);
  });

  test('trims name and delegates creation to repository', () async {
    when(
      () => repository.createSubject(name: 'Algebra', colorValue: validColor),
    ).thenAnswer((_) async {});

    await useCase(name: '  Algebra  ', colorValue: validColor);

    verify(
      () => repository.createSubject(name: 'Algebra', colorValue: validColor),
    ).called(1);
  });

  test('throws ValidationFailure when name is invalid', () async {
    await expectLater(
      useCase(name: '   ', colorValue: validColor),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });

  test('throws ValidationFailure when color is not in palette', () async {
    await expectLater(
      useCase(name: 'Algebra', colorValue: 0xFF000001),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });

  test('propagates repository failure', () async {
    when(
      () => repository.createSubject(name: 'Algebra', colorValue: validColor),
    ).thenThrow(const NetworkFailure('No connection.'));

    await expectLater(
      useCase(name: 'Algebra', colorValue: validColor),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
