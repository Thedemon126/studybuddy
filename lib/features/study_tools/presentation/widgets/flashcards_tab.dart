import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/ai/ai_config.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({required this.noteContent, super.key});

  final String noteContent;

  @override
  Widget build(BuildContext context) {
    final tooShort = noteContent.trim().length < AiConfig.minNoteLength;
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
              const Text(
                'Write at least 200 characters to use AI tools',
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: tooShort ? null : null,
              child: const Text('Generate flashcards'),
            ),
            if (!tooShort) ...[
              const SizedBox(height: 8),
              Text(
                'Flashcards generation is coming next.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
