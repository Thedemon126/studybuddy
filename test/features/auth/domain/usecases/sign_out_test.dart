import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignOut useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignOut(repository);
  });

  test('delegates signOut to repository', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await useCase();

    verify(() => repository.signOut()).called(1);
  });

  test('propagates Failure from repository', () async {
    when(() => repository.signOut())
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase(), throwsA(isA<NetworkFailure>()));
  });
}
