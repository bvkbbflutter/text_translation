import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();

  // Callback for speaking state
  Function(bool)? onSpeakingChanged;

  TTSService() {
    _flutterTts.setSpeechRate(0.5);
    _flutterTts.setVolume(1.0);
    _flutterTts.setPitch(1.0);

    // Listen for speech state
    _flutterTts.setStartHandler(() {
      onSpeakingChanged?.call(true);
    });
    _flutterTts.setCompletionHandler(() {
      onSpeakingChanged?.call(false);
    });
    _flutterTts.setCancelHandler(() {
      onSpeakingChanged?.call(false);
    });
  }

  Future<void> speak(String text, {String langCode = "en-US"}) async {
    if (text.trim().isEmpty) return;
    await _flutterTts.setLanguage(langCode);
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    onSpeakingChanged?.call(false);
  }
}




// import 'package:flutter_tts/flutter_tts.dart';

// class TTSService {
//   final FlutterTts _flutterTts = FlutterTts();

//   TTSService() {
//     // Default settings
//     _flutterTts.setSpeechRate(0.5); // Speed (0.0 → slow, 1.0 → fast)
//     _flutterTts.setVolume(1.0); // Volume (0.0 → mute, 1.0 → full)
//     _flutterTts.setPitch(1.0); // Pitch (0.5 → low, 2.0 → high)
//   }

//   /// Speaks the given [text] in the provided [langCode] (e.g., "en-US", "hi-IN").
//   Future<void> speak(String text, {String langCode = "en-US"}) async {
//     if (text.trim().isEmpty) return;

//     try {
//       await _flutterTts.setLanguage(langCode);
//       await _flutterTts.speak(text);
//     } catch (e) {
//       print("TTS error: $e");
//     }
//   }

//   /// Stops any ongoing speech.
//   Future<void> stop() async {
//     try {
//       await _flutterTts.stop();
//     } catch (e) {
//       print("TTS stop error: $e");
//     }
//   }

//   /// Pauses ongoing speech (if supported).
//   Future<void> pause() async {
//     try {
//       await _flutterTts.pause();
//     } catch (e) {
//       print("TTS pause error: $e");
//     }
//   }
// }
