import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  Future<void> generate(Note note) async {
    emit(
      state.copyWith(
        status: QuizStatus.loading,
        questions: const <QuizQuestion>[],
        currentIndex: 0,
        clearSelected: true,
        score: 0,
        errorMessage: null,
      ),
    );
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(
        QuizState(
          status: QuizStatus.success,
          questions: questions,
          currentIndex: 0,
          score: 0,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: QuizStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: QuizStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void answer(int optionIndex) {
    final currentState = state;
    if (currentState.status != QuizStatus.success ||
        currentState.isComplete ||
        currentState.selectedIndex != null ||
        optionIndex < 0 ||
        optionIndex >=
            currentState.questions[currentState.currentIndex].options.length) {
      return;
    }
    final isCorrect =
        currentState.questions[currentState.currentIndex].correctIndex ==
        optionIndex;
    emit(
      currentState.copyWith(
        selectedIndex: optionIndex,
        score: currentState.score + (isCorrect ? 1 : 0),
      ),
    );
  }

  void next() {
    if (state.selectedIndex == null || state.isComplete) return;
    emit(
      state.copyWith(currentIndex: state.currentIndex + 1, clearSelected: true),
    );
  }

  void retrySame() {
    if (state.questions.isEmpty) return;
    emit(
      state.copyWith(
        status: QuizStatus.success,
        currentIndex: 0,
        clearSelected: true,
        score: 0,
        errorMessage: null,
      ),
    );
  }

  Future<void> newQuiz(Note note) => generate(note);
}
