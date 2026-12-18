import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

/// Contract for persisting and streaming the current user's subjects.
abstract interface class SubjectsRepository {
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  Future<void> deleteSubject(String subjectId);
}
