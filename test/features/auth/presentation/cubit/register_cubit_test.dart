import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;

  setUp(() {
    register = MockRegister();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );

  group('RegisterCubit', () {
    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, success] when Register succeeds',
      build: () {
        when(
          () => register(
            displayName: 'Alice',
            email: 'alice@univ.edu',
            password: 'password123',
          ),
        ).thenAnswer((_) async => user);
        return RegisterCubit(register);
      },
      act: (cubit) => cubit.submit(
        displayName: 'Alice',
        email: 'alice@univ.edu',
        password: 'password123',
      ),
      expect: () => const [
        RegisterState(status: RegisterStatus.loading),
        RegisterState(status: RegisterStatus.success),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, failure] when Register throws AuthFailure',
      build: () {
        when(
          () => register(
            displayName: 'Alice',
            email: 'alice@univ.edu',
            password: 'password123',
          ),
        ).thenThrow(const AuthFailure('This email is already used'));
        return RegisterCubit(register);
      },
      act: (cubit) => cubit.submit(
        displayName: 'Alice',
        email: 'alice@univ.edu',
        password: 'password123',
      ),
      expect: () => const [
        RegisterState(status: RegisterStatus.loading),
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ],
    );
  });
}
