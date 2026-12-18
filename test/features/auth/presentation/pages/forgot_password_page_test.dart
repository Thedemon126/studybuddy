import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

void main() {
  late MockForgotPasswordCubit forgotPasswordCubit;

  setUp(() async {
    await sl.reset();
    forgotPasswordCubit = MockForgotPasswordCubit();
    when(() => forgotPasswordCubit.submit(any())).thenAnswer((_) async {});
    sl.registerFactory<ForgotPasswordCubit>(() => forgotPasswordCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows loading indicator while sending link', (tester) async {
    whenListen(
      forgotPasswordCubit,
      const Stream<ForgotPasswordState>.empty(),
      initialState: const ForgotPasswordState(
        status: ForgotPasswordStatus.loading,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows neutral confirmation message on success', (tester) async {
    whenListen(
      forgotPasswordCubit,
      const Stream<ForgotPasswordState>.empty(),
      initialState: const ForgotPasswordState(
        status: ForgotPasswordStatus.success,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });

  testWidgets('shows error snackbar on failure', (tester) async {
    whenListen(
      forgotPasswordCubit,
      Stream.fromIterable([
        const ForgotPasswordState(status: ForgotPasswordStatus.loading),
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ]),
      initialState: const ForgotPasswordState(),
    );

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
  });
}
