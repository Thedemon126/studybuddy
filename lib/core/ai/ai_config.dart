/// Central configuration for Firebase AI Logic (Gemini).
abstract final class AiConfig {
  /// Stable general-use Gemini model (verified against
  /// https://firebase.google.com/docs/ai-logic/models).
  static const String modelName = 'gemini-3.5-flash-lite';

  /// Maximum character length for note content sent to the model.
  static const int maxNoteContentLength = 20000;
}
