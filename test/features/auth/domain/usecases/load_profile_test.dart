import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/load_profile.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late LoadProfile useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = LoadProfile(repository);
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );

  test('returns AppUser from repository on success', () async {
    when(() => repository.loadProfile()).thenAnswer((_) async => user);

    final result = await useCase();

    expect(result, user);
    verify(() => repository.loadProfile()).called(1);
  });

  test('propagates Failure from repository', () async {
    when(() => repository.loadProfile())
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase(), throwsA(isA<NetworkFailure>()));
  });
}
