import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice B.',
  );

  test('trims name and returns updated AppUser on success', () async {
    when(() => repository.updateDisplayName('Alice B.'))
        .thenAnswer((_) async => updatedUser);

    final result = await useCase('  Alice B.  ');

    expect(result, updatedUser);
    verify(() => repository.updateDisplayName('Alice B.')).called(1);
  });

  test(
    'throws ValidationFailure for invalid name without calling repo',
    () async {
      await expectLater(() => useCase('A'), throwsA(isA<ValidationFailure>()));
      verifyNever(() => repository.updateDisplayName(any()));
    },
  );

  test('propagates Failure from repository', () async {
    when(() => repository.updateDisplayName('Alice B.'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase('Alice B.'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
