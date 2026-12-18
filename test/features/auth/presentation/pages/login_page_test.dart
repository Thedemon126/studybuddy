import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit loginCubit;

  setUp(() async {
    await sl.reset();
    loginCubit = MockLoginCubit();
    when(
      () => loginCubit.submit(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => loginCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'shows CircularProgressIndicator and disables button while loading',
    (tester) async {
      when(() => loginCubit.state)
          .thenReturn(const LoginState(status: LoginStatus.loading));
      whenListen(
        loginCubit,
        const Stream<LoginState>.empty(),
        initialState: const LoginState(status: LoginStatus.loading),
      );

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('shows error snackbar when failure state is emitted', (
    tester,
  ) async {
    whenListen(
      loginCubit,
      Stream.fromIterable([
        const LoginState(status: LoginStatus.loading),
        const LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ]),
      initialState: const LoginState(),
    );

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pump();

    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  testWidgets(
    'validates fields locally without calling cubit on invalid input',
    (tester) async {
      whenListen(
        loginCubit,
        const Stream<LoginState>.empty(),
        initialState: const LoginState(),
      );

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(
        () => loginCubit.submit(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );
}
