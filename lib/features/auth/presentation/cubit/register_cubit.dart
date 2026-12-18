import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

/// Handles account registration state transitions.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  /// Creates a new user account and profile.
  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      await _register(
        displayName: displayName,
        email: email,
        password: password,
      );
      if (!isClosed) {
        emit(state.copyWith(status: RegisterStatus.success));
      }
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            errorMessage: f.message,
          ),
        );
      }
    }
  }
}
