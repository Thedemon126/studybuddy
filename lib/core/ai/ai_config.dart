/// Central configuration for Firebase AI Logic (Gemini).
abstract final class AiConfig {
  // TODO: Set the Gemini model name after checking the Firebase AI Logic models page.
  static const String modelName = '';

  /// Maximum character length for note content sent to the model.
  static const int maxNoteContentLength = 20000;
}
