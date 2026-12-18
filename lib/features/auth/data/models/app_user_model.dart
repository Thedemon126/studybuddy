import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Firestore/FirebaseAuth representation of [AppUser].
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  /// Builds an [AppUserModel] from a Firestore document map.
  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) {
    return AppUserModel(
      id: id,
      email: (map['email'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
    );
  }

  /// Builds an [AppUserModel] from a FirebaseAuth [User].
  factory AppUserModel.fromFirebaseUser(User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// Map written when creating `users/{uid}` on registration.
  Map<String, Object?> toCreateMap() => {
    'displayName': displayName,
    'email': email,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Map written when updating `users/{uid}` on profile edit.
  Map<String, Object?> toUpdateMap() => {'displayName': displayName};

  /// Converts this data model to a pure-Dart [AppUser] entity.
  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
