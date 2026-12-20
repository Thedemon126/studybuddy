import 'package:firebase_ai/firebase_ai.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/data/models/flashcard_response_parser.dart';
import 'package:studybuddy/features/study_tools/data/models/quiz_response_parser.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Sends text parts to the model and returns its generated text.
typedef AiTextGenerator = Future<String> Function(List<String> parts);

/// Creates a text generator for the configured model name.
typedef AiTextGeneratorFactory = AiTextGenerator Function(String modelName);

/// Sends text parts with a generation config and returns the generated text.
typedef AiStructuredGenerator = Future<String> Function(
  List<String> parts,
  GenerationConfig generationConfig,
);

/// Creates a structured generator for the configured model name.
typedef AiStructuredGeneratorFactory = AiStructuredGenerator Function(
  String modelName,
);

/// Firebase AI Logic implementation of [StudyAiRepository].
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl({
    AiTextGeneratorFactory? generatorFactory,
    AiStructuredGeneratorFactory? structuredGeneratorFactory,
  }) : _generatorFactory = generatorFactory ?? _firebaseGenerator,
       _structuredGeneratorFactory =
           structuredGeneratorFactory ?? _firebaseStructuredGenerator;

  final AiTextGeneratorFactory _generatorFactory;
  final AiStructuredGeneratorFactory _structuredGeneratorFactory;

  static const FlashcardResponseParser _flashcardParser =
      FlashcardResponseParser();
  static const QuizResponseParser _quizParser = QuizResponseParser();
  static const AiFailure _invalidAiFailure = AiFailure(
    "AI couldn't generate this. Try again.",
  );
  static const AiFailure _busyAiFailure = AiFailure(
    'AI is busy right now. Try again later.',
  );
  static const AiFailure _rateLimitAiFailure = AiFailure(
    'Too many requests, wait a minute and try again.',
  );

  static final Schema _quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        minItems: AiConfig.quizSize,
        maxItems: AiConfig.quizSize,
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(
              minItems: 4,
              maxItems: 4,
              items: Schema.string(),
            ),
            'correctIndex': Schema.integer(minimum: 0, maximum: 3),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final GenerationConfig _quizGenerationConfig = GenerationConfig(
    responseMimeType: 'application/json',
    responseSchema: _quizSchema,
  );

  static final Schema _flashcardSchema = Schema.object(
    properties: {
      'flashcards': Schema.array(
        minItems: AiConfig.flashcardCount,
        maxItems: AiConfig.flashcardCount,
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  static final GenerationConfig _flashcardGenerationConfig = GenerationConfig(
    responseMimeType: 'application/json',
    responseSchema: _flashcardSchema,
  );

  static AiTextGenerator _firebaseGenerator(String modelName) {
    final model = FirebaseAI.googleAI().generativeModel(model: modelName);
    return (parts) async {
      final response = await model.generateContent([
        for (final part in parts) Content.text(part),
      ]);
      return response.text?.trim() ?? '';
    };
  }

  static AiStructuredGenerator _firebaseStructuredGenerator(String modelName) {
    final model = FirebaseAI.googleAI().generativeModel(model: modelName);
    return (parts, generationConfig) async {
      final response = await model.generateContent([
        for (final part in parts) Content.text(part),
      ], generationConfig: generationConfig);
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

  static const String _quizPrompt =
      '''
You are a study assistant. Create a multiple-choice quiz from the student's note.
Rules:
- Use the same language as the note.
- Return exactly ${AiConfig.quizSize} questions.
- Give every question exactly 4 options.
- Mark exactly one correct answer with its zero-based correctIndex.
- Write a one-sentence explanation for the correct answer.
- Do not add information that is not in the note.
''';

  static const String _flashcardPrompt =
      '''
You are a study assistant. Create flashcards from the student's note.
Rules:
- Use the same language as the note.
- Return exactly ${AiConfig.flashcardCount} cards.
- Put a question or term on the front.
- Put the answer on the back in at most 30 words.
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
        throw _invalidAiFailure;
      }
      return text;
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapFirebaseAiException(e);
    } catch (_) {
      throw _invalidAiFailure;
    }
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    try {
      final generate = _structuredGeneratorFactory(AiConfig.modelName);
      final generated = await generate([
        _quizPrompt,
        'Note title: ${note.title}\n\nNote content:\n${note.content}',
      ], _quizGenerationConfig);
      return _quizParser.parse(generated);
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapFirebaseAiException(e);
    } catch (_) {
      throw _invalidAiFailure;
    }
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    try {
      final generate = _structuredGeneratorFactory(AiConfig.modelName);
      final generated = await generate([
        _flashcardPrompt,
        'Note title: ${note.title}\n\nNote content:\n${note.content}',
      ], _flashcardGenerationConfig);
      return _flashcardParser.parse(generated);
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapFirebaseAiException(e);
    } catch (_) {
      throw _invalidAiFailure;
    }
  }

  static AiFailure _mapFirebaseAiException(FirebaseAIException e) {
    final message = e.message.toLowerCase();
    if (message.contains('429') || message.contains('too many requests')) {
      return _rateLimitAiFailure;
    }
    if (message.contains('quota') ||
        message.contains('rate') ||
        message.contains('unavailable') ||
        message.contains('resource-exhausted')) {
      return _busyAiFailure;
    }
    return _invalidAiFailure;
  }

  static bool _isValidSummary(String text) {
    final lines = text.split('\n').map((line) => line.trim()).toList();
    if (lines.length < 3 || lines.length > 6) return false;
    return lines.every((line) => line.startsWith('- ') && line.length > 2);
  }
}
