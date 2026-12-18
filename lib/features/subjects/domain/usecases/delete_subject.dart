import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';

/// Deletes a subject and all of its notes.
class DeleteSubject {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call(String subjectId) async =>
      _repository.deleteSubject(subjectId);
}
