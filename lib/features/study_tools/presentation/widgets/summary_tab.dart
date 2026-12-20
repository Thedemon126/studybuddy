import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  static const String shortNoteHint =
      'Write at least 200 characters to use AI tools';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        if (state.status == SummaryStatus.initial ||
            (state.status == SummaryStatus.loading && state.note == null)) {
          return const Center(child: CircularProgressIndicator());
        }

        final note = state.note;
        if (note == null) {
          return _ErrorView(
            message: state.errorMessage ?? 'Unable to load note.',
            onRetry: null,
          );
        }

        final tooShort = note.content.trim().length < AiConfig.minNoteLength;
        final hasSummary = (note.summary ?? '').trim().isNotEmpty;
        final isLoading = state.status == SummaryStatus.loading;

        if (state.status == SummaryStatus.failure && !hasSummary) {
          return _ErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: tooShort
                ? null
                : () => context.read<SummaryCubit>().generate(),
            hint: tooShort ? shortNoteHint : null,
          );
        }

        if (!hasSummary) {
          return _IdleView(
            tooShort: tooShort,
            isLoading: isLoading,
            onGenerate: () => context.read<SummaryCubit>().generate(),
            errorMessage: state.status == SummaryStatus.failure
                ? state.errorMessage
                : null,
          );
        }

        return _SummaryResultView(
          note: note,
          tooShort: tooShort,
          isLoading: isLoading,
          errorMessage: state.status == SummaryStatus.failure
              ? state.errorMessage
              : null,
          onRegenerate: () => context.read<SummaryCubit>().generate(),
        );
      },
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({
    required this.tooShort,
    required this.isLoading,
    required this.onGenerate,
    this.errorMessage,
  });

  final bool tooShort;
  final bool isLoading;
  final VoidCallback onGenerate;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.summarize_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Generate a short summary of your note.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (tooShort) ...[
              const SizedBox(height: 12),
              Text(
                SummaryTab.shortNoteHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(errorMessage!, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: tooShort || isLoading ? null : onGenerate,
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Generate summary'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryResultView extends StatelessWidget {
  const _SummaryResultView({
    required this.note,
    required this.tooShort,
    required this.isLoading,
    required this.onRegenerate,
    this.errorMessage,
  });

  final Note note;
  final bool tooShort;
  final bool isLoading;
  final VoidCallback onRegenerate;
  final String? errorMessage;

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final summary = note.summary ?? '';
    final summaryUpdatedAt = note.summaryUpdatedAt;
    final noteUpdatedAt = note.updatedAt;
    final isStale =
        summaryUpdatedAt != null &&
        noteUpdatedAt != null &&
        noteUpdatedAt.isAfter(summaryUpdatedAt);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isStale)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Your note changed since this summary',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        if (isStale) const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                summaryUpdatedAt == null
                    ? 'Summary'
                    : 'Summary · ${_formatDate(summaryUpdatedAt)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: tooShort || isLoading ? null : onRegenerate,
              child: const Text('Regenerate'),
            ),
          ],
        ),
        if (tooShort) ...[
          const SizedBox(height: 4),
          Text(SummaryTab.shortNoteHint),
        ],
        if (errorMessage != null && !isLoading) ...[
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: tooShort ? null : onRegenerate,
            child: const Text('Retry'),
          ),
        ],
        const SizedBox(height: 8),
        if (isLoading) const LinearProgressIndicator(),
        if (isLoading) const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(summary),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, this.onRetry, this.hint});

  final String message;
  final VoidCallback? onRetry;
  final String? hint;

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
