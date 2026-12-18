import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );

  test('normalizes email and returns AppUser on success', () async {
    when(
      () => repository.signIn(email: 'alice@univ.edu', password: 'password123'),
    ).thenAnswer((_) async => user);

    final result = await useCase(
      email: '  Alice@Univ.EDU ',
      password: 'password123',
    );

    expect(result, user);
    verify(
      () => repository.signIn(email: 'alice@univ.edu', password: 'password123'),
    ).called(1);
  });

  test(
    'throws ValidationFailure and skips repository when email is invalid',
    () async {
      await expectLater(
        () => useCase(email: 'bad-email', password: 'password123'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );

  test('propagates AuthFailure from repository', () async {
    when(() => repository.signIn(email: 'alice@univ.edu', password: 'wrong'))
        .thenThrow(const AuthFailure('Wrong email or password'));

    await expectLater(
      () => useCase(email: 'alice@univ.edu', password: 'wrong'),
      throwsA(isA<AuthFailure>()),
    );
  });
}
