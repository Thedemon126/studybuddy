import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

/// Lifecycle status for [NotesState].
enum NotesStatus { initial, loading, success, failure, subjectDeleted }

/// Immutable state for the subject notes list screen.
class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.subject,
    this.notes = const [],
    this.hasLoaded = false,
    this.errorMessage,
  });

  final NotesStatus status;
  final Subject? subject;
  final List<Note> notes;
  final bool hasLoaded;
  final String? errorMessage;

  NotesState copyWith({
    NotesStatus? status,
    Subject? subject,
    List<Note>? notes,
    bool? hasLoaded,
    String? errorMessage,
  }) => NotesState(
    status: status ?? this.status,
    subject: subject ?? this.subject,
    notes: notes ?? this.notes,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, subject, notes, hasLoaded, errorMessage];
}
