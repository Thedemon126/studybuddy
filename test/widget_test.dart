import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/app.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockWatchAuthState watchAuthState;
  late MockGetCurrentUser getCurrentUser;
  late MockLoginCubit loginCubit;

  setUp(() async {
    await sl.reset();
    watchAuthState = MockWatchAuthState();
    getCurrentUser = MockGetCurrentUser();
    loginCubit = MockLoginCubit();

    when(() => watchAuthState()).thenAnswer((_) => const Stream.empty());
    when(() => getCurrentUser()).thenReturn(null);
    whenListen(
      loginCubit,
      const Stream<LoginState>.empty(),
      initialState: const LoginState(),
    );

    sl.registerLazySingleton<WatchAuthState>(() => watchAuthState);
    sl.registerLazySingleton<GetCurrentUser>(() => getCurrentUser);
    sl.registerFactory<LoginCubit>(() => loginCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('StudyBuddyApp redirects signed-out user to login route', (
    tester,
  ) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });
}
