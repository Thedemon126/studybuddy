import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({required this.note, super.key});

  static const String shortNoteHint =
      'Write at least 200 characters to use AI tools';

  final Note? note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        final tooShort =
            note == null ||
            note!.content.trim().length < AiConfig.minNoteLength;

        if (state.status == QuizStatus.loading) {
          return const _LoadingView();
        }

        if (state.status == QuizStatus.failure) {
          return _ErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            hint: tooShort ? shortNoteHint : null,
            onRetry: tooShort
                ? null
                : () => context.read<QuizCubit>().generate(note!),
          );
        }

        if (state.status == QuizStatus.success && state.questions.isNotEmpty) {
          if (state.isComplete) {
            return _ScoreView(
              score: state.score,
              total: state.questions.length,
              onRetrySame: () => context.read<QuizCubit>().retrySame(),
              onNewQuiz: tooShort
                  ? null
                  : () => context.read<QuizCubit>().newQuiz(note!),
            );
          }
          return _QuestionView(
            state: state,
            onAnswer: context.read<QuizCubit>().answer,
            onNext: context.read<QuizCubit>().next,
          );
        }

        return _IdleView(
          tooShort: tooShort,
          onGenerate: () => context.read<QuizCubit>().generate(note!),
        );
      },
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.tooShort, required this.onGenerate});

  final bool tooShort;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.quiz_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Test yourself with a quick quiz.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (tooShort) ...[
              const SizedBox(height: 12),
              Text(
                QuizTab.shortNoteHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: tooShort ? null : onGenerate,
              child: const Text('Generate quiz'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Generating quiz...'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, this.hint, this.onRetry});

  final String message;
  final String? hint;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (hint != null) ...[
              const SizedBox(height: 8),
              Text(hint!, textAlign: TextAlign.center),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.state,
    required this.onAnswer,
    required this.onNext,
  });

  final QuizState state;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final question = state.questions[state.currentIndex];
    final answered = state.selectedIndex != null;
    final isCorrect = question.correctIndex == state.selectedIndex;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Question ${state.currentIndex + 1} / ${state.questions.length}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        Text(question.question, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        for (var index = 0; index < question.options.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: answered ? null : () => onAnswer(index),
              child: Text(question.options[index]),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 8),
          Text(
            isCorrect ? 'Correct' : 'Not quite',
            style: TextStyle(
              color: isCorrect
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(question.explanation),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            child: Text(
              state.currentIndex + 1 == state.questions.length
                  ? 'See score'
                  : 'Next question',
            ),
          ),
        ],
      ],
    );
  }
}

class _ScoreView extends StatelessWidget {
  const _ScoreView({
    required this.score,
    required this.total,
    required this.onRetrySame,
    required this.onNewQuiz,
  });

  final int score;
  final int total;
  final VoidCallback onRetrySame;
  final VoidCallback? onNewQuiz;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your score: $score / $total',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onRetrySame,
              child: const Text('Retry same quiz'),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: onNewQuiz, child: const Text('New quiz')),
          ],
        ),
      ),
    );
  }
}
