import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

/// Handles user sign-in state transitions.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  /// Attempts to sign in with [email] and [password].
  Future<void> submit({required String email, required String password}) async {
    emit(state.copyWith(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (!isClosed) {
        emit(state.copyWith(status: LoginStatus.success));
      }
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(status: LoginStatus.failure, errorMessage: f.message),
        );
      }
    }
  }
}
