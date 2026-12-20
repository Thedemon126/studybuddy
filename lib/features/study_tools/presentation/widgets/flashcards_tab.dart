import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({required this.note, super.key});

  static const String shortNoteHint =
      'Write at least 200 characters to use AI tools';

  final Note? note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        final tooShort =
            note == null ||
            note!.content.trim().length < AiConfig.minNoteLength;
        final cubit = context.read<FlashcardsCubit>();

        if (state.status == FlashcardsStatus.loading) {
          return const _LoadingView();
        }

        if (state.status == FlashcardsStatus.failure) {
          return _ErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            hint: tooShort ? shortNoteHint : null,
            onRetry: tooShort ? null : () => cubit.generate(note!),
          );
        }

        if (state.status == FlashcardsStatus.success &&
            state.cards.isNotEmpty) {
          return _DeckView(
            state: state,
            onFlip: cubit.flip,
            onNext: cubit.next,
            onPrevious: cubit.previous,
          );
        }

        return _IdleView(
          tooShort: tooShort,
          onGenerate: () => cubit.generate(note!),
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
            const Icon(Icons.style_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Review key points with flashcards.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (tooShort) ...[
              const SizedBox(height: 12),
              Text(
                FlashcardsTab.shortNoteHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: tooShort ? null : onGenerate,
              child: const Text('Generate flashcards'),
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
          Text('Generating flashcards...'),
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

class _DeckView extends StatelessWidget {
  const _DeckView({
    required this.state,
    required this.onFlip,
    required this.onNext,
    required this.onPrevious,
  });

  final FlashcardsState state;
  final VoidCallback onFlip;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  Widget build(BuildContext context) {
    final card = state.cards[state.currentIndex];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.currentIndex + 1} / ${state.cards.length}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              key: const Key('flashcard-card'),
              onTap: onFlip,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity;
                if (velocity == null) return;
                if (velocity < 0) onNext();
                if (velocity > 0) onPrevious();
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Card(
                  key: ValueKey('${state.currentIndex}-${state.isFlipped}'),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 180),
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.center,
                    child: Text(
                      state.isFlipped ? card.back : card.front,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.isFlipped ? 'Back' : 'Front',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: state.canGoPrevious ? onPrevious : null,
                  child: const Text('Previous'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: state.canGoNext ? onNext : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
