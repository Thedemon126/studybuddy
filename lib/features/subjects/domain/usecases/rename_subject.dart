import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

/// Validates and renames an existing subject.
class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) async {
    final nameError = SubjectValidators.validateName(name);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
