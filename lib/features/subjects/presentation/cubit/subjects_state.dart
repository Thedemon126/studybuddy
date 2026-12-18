import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

/// Lifecycle status for [SubjectsState].
enum SubjectsStatus { initial, loading, success, failure }

/// Immutable state for the subjects list screen.
class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.hasLoaded = false,
    this.errorMessage,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;
  final bool hasLoaded;
  final String? errorMessage;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    bool? hasLoaded,
    String? errorMessage,
  }) => SubjectsState(
    status: status ?? this.status,
    subjects: subjects ?? this.subjects,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, subjects, hasLoaded, errorMessage];
}
