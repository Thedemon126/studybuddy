/// Central configuration for Firebase AI Logic (Gemini).
abstract final class AiConfig {
  /// Stable general-use Gemini model (verified against
  /// https://firebase.google.com/docs/ai-logic/models).
  static const String modelName = 'gemini-4-hydrogen';

  /// Minimum note content length required before AI tools can run.
  static const int minNoteLength = 200;

  /// Number of questions in one generated quiz.
  static const int quizSize = 5;

  /// Maximum character length for note content sent to the model.
  static const int maxNoteContentLength = 20000;
}
