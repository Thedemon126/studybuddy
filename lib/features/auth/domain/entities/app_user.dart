import 'package:equatable/equatable.dart';

/// Authenticated student user in the domain layer.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  @override
  List<Object?> get props => [id, email, displayName];
}
