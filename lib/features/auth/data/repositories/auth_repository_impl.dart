import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

/// FirebaseAuth and Cloud Firestore implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map(
      (user) =>
          user == null ? null : AppUserModel.fromFirebaseUser(user).toEntity(),
    );
  }

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  @override
  Future<AppUser> loadProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Not signed in.');
    }
    try {
      final doc = await _users.doc(user.uid).get();
      final data = doc.data();
      if (doc.exists && data != null) {
        return AppUserModel.fromMap(user.uid, data).toEntity();
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Wrong email or password');
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }

    final user = credential.user;
    if (user == null) {
      throw const AuthFailure('Unable to create account.');
    }

    final model = AppUserModel(
      id: user.uid,
      email: user.email ?? email,
      displayName: displayName,
    );

    try {
      await user.updateDisplayName(displayName);
      await _writeProfileWithRetry(model);
      return model.toEntity();
    } on Failure {
      await _safeSignOut();
      rethrow;
    } catch (_) {
      await _safeSignOut();
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Never disclose whether an account exists for the given email.
      if (e.code == 'user-not-found') return;
      throw _mapAuthException(e);
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<AppUser> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Not signed in.');
    }
    final model = AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: displayName,
    );
    try {
      await _users
          .doc(user.uid)
          .set(model.toUpdateMap(), SetOptions(merge: true));
      await user.updateDisplayName(displayName);
      return model.toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  Future<void> _writeProfileWithRetry(AppUserModel model) async {
    final docRef = _users.doc(model.id);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await docRef.set(model.toCreateMap());
        return;
      } on FirebaseException catch (e) {
        if (attempt == 1) throw _mapFirestoreException(e);
      } catch (_) {
        if (attempt == 1) {
          throw const NetworkFailure('No connection. Try again.');
        }
      }
    }
  }

  Future<void> _safeSignOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Best-effort cleanup so no half-created session remains signed in.
    }
  }

  Failure _mapAuthException(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => const AuthFailure('This email is already used'),
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-email' => const AuthFailure('Wrong email or password'),
      'weak-password' => const AuthFailure(
        'Password must be at least 8 characters',
      ),
      'too-many-requests' => const AuthFailure(
        'Too many attempts. Wait a moment.',
      ),
      'network-request-failed' => const NetworkFailure(
        'No connection. Try again.',
      ),
      'user-disabled' => const AuthFailure('This account has been disabled.'),
      _ => const AuthFailure('Authentication failed. Try again.'),
    };
  }

  Failure _mapFirestoreException(FirebaseException e) {
    return switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
      _ => const NetworkFailure('Unable to save profile. Try again.'),
    };
  }
}
