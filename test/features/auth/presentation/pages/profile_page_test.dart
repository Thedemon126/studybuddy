import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockProfileCubit profileCubit;

  setUp(() async {
    await sl.reset();
    profileCubit = MockProfileCubit();
    when(() => profileCubit.load()).thenAnswer((_) async {});
    when(() => profileCubit.saveDisplayName(any())).thenAnswer((_) async {});
    when(() => profileCubit.signOut()).thenAnswer((_) async {});
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );

  testWidgets('renders loading indicator while profile loads', (tester) async {
    whenListen(
      profileCubit,
      const Stream<ProfileState>.empty(),
      initialState: const ProfileState(status: ProfileStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state with retry button when load fails', (
    tester,
  ) async {
    whenListen(
      profileCubit,
      const Stream<ProfileState>.empty(),
      initialState: const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    verify(() => profileCubit.load()).called(2);
  });

  testWidgets(
    'renders editable name, read-only email, and actions when loaded',
    (tester) async {
      whenListen(
        profileCubit,
        Stream.value(
          const ProfileState(status: ProfileStatus.loaded, user: user),
        ),
        initialState: const ProfileState(status: ProfileStatus.loading),
      );

      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pump();

      expect(find.text('A'), findsOneWidget);
      expect(find.text('alice@univ.edu'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Sign out'), findsOneWidget);

      final emailField = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'alice@univ.edu'),
      );
      expect(emailField.enabled, isFalse);
    },
  );
}
