import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late StreamController<AppUser?> authController;
  late MockWatchAuthState watchAuthState;
  late MockGetCurrentUser getCurrentUser;
  late MockLoginCubit loginCubit;
  late MockRegisterCubit registerCubit;
  late MockSubjectsCubit subjectsCubit;

  const user = AppUser(
    id: 'uid-1',
    email: 'alice@univ.edu',
    displayName: 'Alice',
  );

  setUp(() async {
    await sl.reset();
    authController = StreamController<AppUser?>.broadcast();
    watchAuthState = MockWatchAuthState();
    getCurrentUser = MockGetCurrentUser();
    loginCubit = MockLoginCubit();
    registerCubit = MockRegisterCubit();
    subjectsCubit = MockSubjectsCubit();

    when(() => watchAuthState()).thenAnswer((_) => authController.stream);
    when(() => subjectsCubit.start()).thenAnswer((_) async {});
    whenListen(
      loginCubit,
      const Stream<LoginState>.empty(),
      initialState: const LoginState(),
    );
    whenListen(
      registerCubit,
      const Stream<RegisterState>.empty(),
      initialState: const RegisterState(),
    );
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.success,
        hasLoaded: true,
      ),
    );

    sl.registerFactory<LoginCubit>(() => loginCubit);
    sl.registerFactory<RegisterCubit>(() => registerCubit);
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() async {
    await authController.close();
    await sl.reset();
  });

  testWidgets('redirects signed-out user from protected route to /login', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(null);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
      initialLocation: AppRoutes.subjects,
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    router.dispose();
  });

  testWidgets('redirects signed-in user from /login to /subjects', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(user);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
      initialLocation: AppRoutes.login,
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsWidgets);
    router.dispose();
  });

  testWidgets('redirects to /login when auth stream emits sign-out', (
    tester,
  ) async {
    AppUser? current = user;
    when(() => getCurrentUser()).thenAnswer((_) => current);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
      initialLocation: AppRoutes.subjects,
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Subjects'), findsWidgets);

    current = null;
    authController.add(null);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    router.dispose();
  });
}
