import 'package:equatable/equatable.dart';

/// Status of the login flow.
enum LoginStatus { initial, loading, success, failure }

/// Immutable state for [LoginCubit].
class LoginState extends Equatable {
  const LoginState({this.status = LoginStatus.initial, this.errorMessage});

  final LoginStatus status;
  final String? errorMessage;

  LoginState copyWith({LoginStatus? status, String? errorMessage}) {
    return LoginState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}
