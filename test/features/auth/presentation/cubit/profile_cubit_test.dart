import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/load_profile.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class MockLoadProfile extends Mock implements LoadProfile {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockLoadProfile loadProfile;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  setUp(() {
    loadProfile = MockLoadProfile();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );
  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice B.',
  );

  group('ProfileCubit', () {
    blocTest<ProfileCubit, ProfileState>(
      'load emits [loading, loaded] when LoadProfile succeeds',
      build: () {
        when(() => loadProfile()).thenAnswer((_) async => user);
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(status: ProfileStatus.loaded, user: user),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'load emits [loading, failure] when LoadProfile throws Failure',
      build: () {
        when(() => loadProfile())
            .thenThrow(const NetworkFailure('No connection. Try again.'));
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'saveDisplayName emits [saving, saved] with updated user',
      build: () {
        when(() => updateDisplayName('Alice B.'))
            .thenAnswer((_) async => updatedUser);
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.saveDisplayName('Alice B.'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(status: ProfileStatus.saved, user: updatedUser),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'saveDisplayName emits [saving, failure] when UpdateDisplayName fails',
      build: () {
        when(() => updateDisplayName('Alice B.'))
            .thenThrow(const NetworkFailure('No connection. Try again.'));
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.saveDisplayName('Alice B.'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(
          status: ProfileStatus.failure,
          user: user,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'signOut emits [saving, signedOut] on success',
      build: () {
        when(() => signOut()).thenAnswer((_) async {});
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.signOut(),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(status: ProfileStatus.signedOut),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'signOut emits [saving, failure] when SignOut fails',
      build: () {
        when(() => signOut())
            .thenThrow(const NetworkFailure('No connection. Try again.'));
        return ProfileCubit(loadProfile, updateDisplayName, signOut);
      },
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.signOut(),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(
          status: ProfileStatus.failure,
          user: user,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
