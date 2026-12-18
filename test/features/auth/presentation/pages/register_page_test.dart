import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit registerCubit;

  setUp(() async {
    await sl.reset();
    registerCubit = MockRegisterCubit();
    when(
      () => registerCubit.submit(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<RegisterCubit>(() => registerCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows progress indicator and disables submit while loading', (
    tester,
  ) async {
    whenListen(
      registerCubit,
      const Stream<RegisterState>.empty(),
      initialState: const RegisterState(status: RegisterStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows field errors and makes no cubit call on invalid form', (
    tester,
  ) async {
    whenListen(
      registerCubit,
      const Stream<RegisterState>.empty(),
      initialState: const RegisterState(),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    verifyNever(
      () => registerCubit.submit(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('shows error snackbar when registration fails', (tester) async {
    whenListen(
      registerCubit,
      Stream.fromIterable([
        const RegisterState(status: RegisterStatus.loading),
        const RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ]),
      initialState: const RegisterState(),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
  });
}
