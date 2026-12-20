import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

enum SummaryStatus { initial, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.note,
    this.errorMessage,
  });

  final SummaryStatus status;
  final Note? note;
  final String? errorMessage;

  SummaryState copyWith({
    SummaryStatus? status,
    Note? note,
    String? errorMessage,
  }) => SummaryState(
    status: status ?? this.status,
    note: note ?? this.note,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, note, errorMessage];
}
