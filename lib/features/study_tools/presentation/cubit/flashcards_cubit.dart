import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FlashcardsStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void flip() {
    if (state.status != FlashcardsStatus.success || state.cards.isEmpty) return;
    emit(state.copyWith(isFlipped: !state.isFlipped));
  }

  void next() {
    if (state.status != FlashcardsStatus.success || !state.canGoNext) return;
    emit(
      state.copyWith(currentIndex: state.currentIndex + 1, isFlipped: false),
    );
  }

  void previous() {
    if (state.status != FlashcardsStatus.success || !state.canGoPrevious) {
      return;
    }
    emit(
      state.copyWith(currentIndex: state.currentIndex - 1, isFlipped: false),
    );
  }
}
