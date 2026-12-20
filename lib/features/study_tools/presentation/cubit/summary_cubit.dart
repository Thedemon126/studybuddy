import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._getNote, this._summarizeNote)
    : super(const SummaryState());

  final GetNote _getNote;
  final SummarizeNote _summarizeNote;

  Future<void> load({required String subjectId, required String noteId}) async {
    emit(state.copyWith(status: SummaryStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: SummaryStatus.success, note: note));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: 'Unable to load note. Try again.',
        ),
      );
    }
  }

  Future<void> generate() async {
    final note = state.note;
    if (note == null) return;
    emit(state.copyWith(status: SummaryStatus.loading));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      final refreshed = await _getNote(
        subjectId: note.subjectId,
        noteId: note.id,
      );
      if (isClosed) return;
      final result = refreshed.summary == null
          ? Note(
              id: refreshed.id,
              subjectId: refreshed.subjectId,
              title: refreshed.title,
              content: refreshed.content,
              summary: summary,
              summaryUpdatedAt: refreshed.summaryUpdatedAt ?? DateTime.now(),
              updatedAt: refreshed.updatedAt,
            )
          : refreshed;
      emit(state.copyWith(status: SummaryStatus.success, note: result));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
          note: state.note,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
          note: state.note,
        ),
      );
    }
  }
}
