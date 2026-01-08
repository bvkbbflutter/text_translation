class Language {
  final String code; // For translation API (e.g., "en")
  final String name; // Display name (e.g., "English")
  final String ttsCode; // For flutter_tts (e.g., "en-US")

  Language({
    required this.code,
    required this.name,
    required this.ttsCode,
  });
}
