import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

/// Firestore serialization model for [Subject].
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  /// Builds a [SubjectModel] from a Firestore document snapshot.
  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    final createdAt = rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null;
    return SubjectModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF3F51B5,
      createdAt: createdAt,
    );
  }

  /// Map written when creating a subject document in Firestore.
  static Map<String, Object?> toCreateMap({
    required String name,
    required int colorValue,
  }) => {
    'name': name,
    'colorValue': colorValue,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Map written when renaming a subject document in Firestore.
  static Map<String, Object?> toRenameMap({required String name}) => {
    'name': name,
  };

  /// Converts this data model into a pure-Dart [Subject] entity.
  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
