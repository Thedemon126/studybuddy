import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';

/// FirebaseAuth and Cloud Firestore implementation of [SubjectsRepository].
class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const int _maxBatchOperations = 500;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('Not signed in.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _subjects(String uid) =>
      _firestore.collection('users').doc(uid).collection('subjects');

  @override
  Stream<List<Subject>> watchSubjects() {
    final String uid;
    try {
      uid = _requireUid();
    } on Failure catch (failure) {
      return Stream.error(failure);
    }

    return _subjects(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubjectModel.fromMap(doc.id, doc.data()).toEntity())
              .toList(growable: false),
        )
        .handleError((Object error) {
          if (error is FirebaseException) {
            throw _mapFirestoreException(error);
          }
          if (error is Failure) {
            throw error;
          }
          throw const NetworkFailure('Unable to load subjects. Try again.');
        });
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final uid = _requireUid();
    try {
      await _subjects(uid)
          .add(SubjectModel.toCreateMap(name: name, colorValue: colorValue));
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to create subject. Try again.');
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    final uid = _requireUid();
    try {
      await _subjects(uid)
          .doc(subjectId)
          .update(SubjectModel.toRenameMap(name: name));
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw const NotFoundFailure('This subject was deleted');
      }
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to rename subject. Try again.');
    }
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final uid = _requireUid();
    final subjectRef = _subjects(uid).doc(subjectId);
    try {
      final notesSnapshot = await subjectRef.collection('notes').get();
      final noteDocs = notesSnapshot.docs;

      // Delete child notes in batches of up to 500 (Firestore batch limit).
      for (var i = 0; i < noteDocs.length; i += _maxBatchOperations) {
        final batch = _firestore.batch();
        final end = (i + _maxBatchOperations < noteDocs.length)
            ? i + _maxBatchOperations
            : noteDocs.length;
        for (var j = i; j < end; j++) {
          batch.delete(noteDocs[j].reference);
        }
        await batch.commit();
      }

      await subjectRef.delete();
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to delete subject. Try again.');
    }
  }

  Failure _mapFirestoreException(FirebaseException e) {
    return switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
      'permission-denied' => const AuthFailure(
        'You do not have permission to access this data.',
      ),
      'not-found' => const NotFoundFailure('This subject was deleted'),
      _ => const NetworkFailure('Something went wrong. Try again.'),
    };
  }
}
