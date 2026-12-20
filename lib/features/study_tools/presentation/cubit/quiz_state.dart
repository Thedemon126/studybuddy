import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

enum QuizStatus { initial, loading, success, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const <QuizQuestion>[],
    this.currentIndex = 0,
    this.selectedIndex,
    this.score = 0,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedIndex;
  final int score;
  final String? errorMessage;

  bool get isComplete =>
      questions.isNotEmpty && currentIndex >= questions.length;

  QuizState copyWith({
    QuizStatus? status,
    List<QuizQuestion>? questions,
    int? currentIndex,
    int? selectedIndex,
    bool clearSelected = false,
    int? score,
    String? errorMessage,
  }) => QuizState(
    status: status ?? this.status,
    questions: questions ?? this.questions,
    currentIndex: currentIndex ?? this.currentIndex,
    selectedIndex: clearSelected ? null : selectedIndex ?? this.selectedIndex,
    score: score ?? this.score,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    questions,
    currentIndex,
    selectedIndex,
    score,
    errorMessage,
  ];
}
