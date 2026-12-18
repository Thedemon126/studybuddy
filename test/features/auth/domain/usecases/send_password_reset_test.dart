import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('normalizes email and calls repository', () async {
    when(() => repository.sendPasswordReset('alice@univ.edu'))
        .thenAnswer((_) async {});

    await useCase('  Alice@Univ.EDU ');

    verify(() => repository.sendPasswordReset('alice@univ.edu')).called(1);
  });

  test('throws ValidationFailure when email is invalid', () async {
    await expectLater(
      () => useCase('invalid'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(any()));
  });

  test('propagates Failure from repository', () async {
    when(() => repository.sendPasswordReset('alice@univ.edu'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase('alice@univ.edu'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
