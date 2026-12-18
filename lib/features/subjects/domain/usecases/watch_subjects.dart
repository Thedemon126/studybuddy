import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';

/// Streams the current user's subjects ordered by creation time ascending.
class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
