import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late GetCurrentUser useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = GetCurrentUser(repository);
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Alice',
  );

  test('returns currentUser when signed in', () {
    when(() => repository.currentUser).thenReturn(user);

    expect(useCase(), user);
  });

  test('returns null when signed out', () {
    when(() => repository.currentUser).thenReturn(null);

    expect(useCase(), isNull);
  });
}
