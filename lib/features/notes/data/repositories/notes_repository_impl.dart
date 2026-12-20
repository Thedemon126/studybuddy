import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';

/// FirebaseAuth and Cloud Firestore implementation of [NotesRepository].
class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('Not signed in.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _notes(
    String uid,
    String subjectId,
  ) => _firestore
      .collection('users')
      .doc(uid)
      .collection('subjects')
      .doc(subjectId)
      .collection('notes');

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    final String uid;
    try {
      uid = _requireUid();
    } on Failure catch (failure) {
      return Stream.error(failure);
    }

    return _notes(uid, subjectId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
              )
              .toList(growable: false),
        )
        .handleError((Object error) {
          if (error is FirebaseException) {
            throw _mapFirestoreException(error);
          }
          if (error is Failure) {
            throw error;
          }
          throw const NetworkFailure('Unable to load notes. Try again.');
        });
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _requireUid();
    try {
      final doc = await _notes(uid, subjectId).doc(noteId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromMap(doc.id, subjectId, data).toEntity();
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to load note. Try again.');
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final uid = _requireUid();
    try {
      await _notes(
        uid,
        subjectId,
      ).add(NoteModel.toCreateMap(title: title, content: content));
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to save note. Try again.');
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final uid = _requireUid();
    try {
      await _notes(uid, subjectId)
          .doc(noteId)
          .update(NoteModel.toUpdateMap(title: title, content: content));
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw const NotFoundFailure('This note was deleted');
      }
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to save note. Try again.');
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    final uid = _requireUid();
    try {
      await _notes(
        uid,
        subjectId,
      ).doc(noteId).update(NoteModel.toSummaryUpdateMap(summary: summary));
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw const NotFoundFailure('This note was deleted');
      }
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to save summary. Try again.');
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _requireUid();
    try {
      await _notes(uid, subjectId).doc(noteId).delete();
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (_) {
      throw const NetworkFailure('Unable to delete note. Try again.');
    }
  }

  Failure _mapFirestoreException(FirebaseException e) {
    return switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
      'permission-denied' => const AuthFailure(
        'You do not have permission to access this data.',
      ),
      'not-found' => const NotFoundFailure('This note was deleted'),
      _ => const NetworkFailure('Something went wrong. Try again.'),
    };
  }
}
