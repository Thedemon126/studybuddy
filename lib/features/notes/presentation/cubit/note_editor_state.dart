import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

/// Lifecycle status for [NoteEditorState].
enum NoteEditorStatus {
  initial,
  loading,
  ready,
  saving,
  saved,
  deleted,
  notFound,
  failure,
}

/// Immutable state for the note editor screen.
class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.isDirty = false,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final Note? note;
  final bool isDirty;
  final String? errorMessage;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    bool? isDirty,
    String? errorMessage,
  }) => NoteEditorState(
    status: status ?? this.status,
    note: note ?? this.note,
    isDirty: isDirty ?? this.isDirty,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, note, isDirty, errorMessage];
}
