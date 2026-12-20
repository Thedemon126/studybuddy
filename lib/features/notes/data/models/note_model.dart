import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

/// Firestore serialization model for [Note].
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  /// Builds a [NoteModel] from a Firestore document snapshot.
  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) {
    final rawUpdatedAt = map['updatedAt'];
    final updatedAt = rawUpdatedAt is Timestamp ? rawUpdatedAt.toDate() : null;
    final rawSummaryUpdatedAt = map['summaryUpdatedAt'];
    final summaryUpdatedAt = rawSummaryUpdatedAt is Timestamp
        ? rawSummaryUpdatedAt.toDate()
        : null;
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: summaryUpdatedAt,
      updatedAt: updatedAt,
    );
  }

  /// Map written when creating a note document in Firestore.
  static Map<String, Object?> toCreateMap({
    required String title,
    required String content,
  }) => {
    'title': title,
    'content': content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Map written when updating a note. Preserves `summary`, `summaryUpdatedAt`,
  /// and `createdAt`.
  static Map<String, Object?> toUpdateMap({
    required String title,
    required String content,
  }) => {
    'title': title,
    'content': content,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Map written when saving an AI summary for a note.
  static Map<String, Object?> toSummaryUpdateMap({required String summary}) => {
    'summary': summary,
    'summaryUpdatedAt': FieldValue.serverTimestamp(),
  };

  /// Converts this data model into a pure-Dart [Note] entity.
  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
