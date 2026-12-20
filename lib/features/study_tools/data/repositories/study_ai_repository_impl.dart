import 'package:firebase_ai/firebase_ai.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Sends text parts to the model and returns its generated text.
typedef AiTextGenerator = Future<String> Function(List<String> parts);

/// Creates a generator for the configured model name.
typedef AiTextGeneratorFactory = AiTextGenerator Function(String modelName);

/// Firebase AI Logic implementation of [StudyAiRepository].
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl({AiTextGeneratorFactory? generatorFactory})
    : _generatorFactory = generatorFactory ?? _firebaseGenerator;

  final AiTextGeneratorFactory _generatorFactory;

  static AiTextGenerator _firebaseGenerator(String modelName) {
    final model = FirebaseAI.googleAI().generativeModel(model: modelName);
    return (parts) async {
      final response = await model.generateContent([
        for (final part in parts) Content.text(part),
      ]);
      return response.text?.trim() ?? '';
    };
  }

  static const String _summaryPrompt = '''
You are a study assistant. Summarize the student's note in 3 to 6 short bullet points.
Rules:
- Use the same language as the note.
- Return only the bullet points.
- Start every line with "- ".
- Keep the summary faithful to the note.
- Do not add information that is not in the note.
''';

  @override
  Future<String> summarize(Note note) async {
    try {
      final generate = _generatorFactory(AiConfig.modelName);
      final generated = await generate([
        _summaryPrompt,
        'Note title: ${note.title}\n\nNote content:\n${note.content}',
      ]);
      final text = generated.trim();
      if (!_isValidSummary(text)) {
        throw const AiFailure("AI couldn't generate this. Try again.");
      }
      return text;
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('quota') ||
          message.contains('rate') ||
          message.contains('unavailable') ||
          message.contains('resource-exhausted')) {
        throw const AiFailure('AI is busy right now. Try again later.');
      }
      throw const AiFailure("AI couldn't generate this. Try again.");
    } catch (_) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
  }

  static bool _isValidSummary(String text) {
    final lines = text.split('\n').map((line) => line.trim()).toList();
    if (lines.length < 3 || lines.length > 6) return false;
    return lines.every((line) => line.startsWith('- ') && line.length > 2);
  }
}
