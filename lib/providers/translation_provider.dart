import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:text_translation/model/language.dart';

import 'package:http/http.dart' as http;
import 'package:text_translation/services/tts_service.dart';
import 'package:translator/translator.dart';

class TranslationProvider with ChangeNotifier {
  String _translatedText = '';
  bool _isLoading = false;
  String _errorMessage = '';

  String get translatedText => _translatedText;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  String _selectedLanguage = 'en';
  String get selectedLanguage => _selectedLanguage;

  // List of supported languages
  // final List<Language> supportedLanguages = [
  //   Language(code: 'en', name: 'English', ttsCode: 'en-US'),
  //   Language(code: 'hi', name: 'Hindi', ttsCode: 'hi-IN'),
  //   Language(code: 'fr', name: 'French', ttsCode: 'fr-FR'),
  //   Language(code: 'es', name: 'Spanish', ttsCode: 'es-ES'),
  //   Language(code: 'de', name: 'German', ttsCode: 'de-DE'),
  //   Language(code: 'it', name: 'Italian', ttsCode: 'it-IT'),
  //   Language(code: 'pt', name: 'Portuguese', ttsCode: 'pt-PT'),
  //   Language(code: 'ru', name: 'Russian', ttsCode: 'ru-RU'),
  //   Language(code: 'ja', name: 'Japanese', ttsCode: 'ja-JP'),
  //   Language(code: 'ko', name: 'Korean', ttsCode: 'ko-KR'),
  // ];

  final List<Language> supportedLanguages = [
    Language(code: 'en', name: 'English', ttsCode: 'en-US'),
    Language(code: 'hi', name: 'Hindi', ttsCode: 'hi-IN'),
    Language(code: 'fr', name: 'French', ttsCode: 'fr-FR'),
    Language(code: 'es', name: 'Spanish', ttsCode: 'es-ES'),
    Language(code: 'de', name: 'German', ttsCode: 'de-DE'),
    Language(code: 'it', name: 'Italian', ttsCode: 'it-IT'),
    Language(code: 'pt', name: 'Portuguese', ttsCode: 'pt-PT'),
    Language(code: 'ru', name: 'Russian', ttsCode: 'ru-RU'),
    Language(code: 'ja', name: 'Japanese', ttsCode: 'ja-JP'),
    Language(code: 'ko', name: 'Korean', ttsCode: 'ko-KR'),
    Language(code: 'te', name: 'Telugu', ttsCode: 'te-IN'), // 👈 Added Telugu
  ];

  void updateLanguage(String? selectedCode) {
    _selectedLanguage = selectedCode!;
    notifyListeners();
  }

  // Future<void> translateText(String text, String targetLanguage) async {
  //   if (text.trim().isEmpty) {
  //     _translatedText = '';
  //     _errorMessage = '';
  //     notifyListeners();
  //     return;
  //   }

  //   _isLoading = true;
  //   _errorMessage = '';
  //   notifyListeners();

  //   try {
  //     // Using Microsoft Translator API (free tier available)
  //     // Alternative: Use Google Translate API, MyMemory API, or LibreTranslate
  //     final response = await _callTranslationAPI(text, targetLanguage);

  //     if (response['success']) {
  //       _translatedText = response['translatedText'];
  //     } else {
  //       _errorMessage = response['error'];
  //       _translatedText = '';
  //     }
  //   } catch (e) {
  //     _errorMessage = 'Translation failed. Please try again.';
  //     _translatedText = '';
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  // Future<Map<String, dynamic>> _callTranslationAPI(
  //     String text, String targetLanguage) async {
  //   try {
  //     // Using MyMemory Translation API (free, no API key required)
  //     final url = Uri.parse(
  //         'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=auto|$targetLanguage');

  //     final response = await http.get(url).timeout(Duration(seconds: 10));

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);

  //       if (data['responseStatus'] == 200) {
  //         return {
  //           'success': true,
  //           'translatedText': data['responseData']['translatedText'],
  //         };
  //       } else {
  //         return {
  //           'success': false,
  //           'error': 'Translation service error',
  //         };
  //       }
  //     } else {
  //       return {
  //         'success': false,
  //         'error': 'Network error: ${response.statusCode}',
  //       };
  //     }
  //   } catch (e) {
  //     return {
  //       'success': false,
  //       'error': 'Connection failed. Please check your internet connection.',
  //     };
  //   }
  // }

  // Future<Map<String, dynamic>> _callTranslationAPI(
  //     String text, String targetLanguage) async {
  //   try {
  //     final url = Uri.parse("https://libretranslate.de/translate");

  //     final response = await http
  //         .post(
  //           url,
  //           headers: {"Content-Type": "application/json"},
  //           body: json.encode({
  //             "q": text,
  //             "source": "auto",
  //             "target": targetLanguage,
  //             "format": "text"
  //           }),
  //         )
  //         .timeout(const Duration(seconds: 10));

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       return {
  //         "success": true,
  //         "translatedText": data["translatedText"],
  //       };
  //     } else {
  //       return {
  //         "success": false,
  //         "error": "Network error: ${response.statusCode}",
  //       };
  //     }
  //   } catch (e) {
  //     return {
  //       "success": false,
  //       "error": "Connection failed. Please check your internet connection.",
  //     };
  //   }
  // }

  final translator = GoogleTranslator();

  void translateText(String text) async {
    if (text.trim().isEmpty) {
      _translatedText = '';
      notifyListeners();
      return;
    }

    // call Google Translate (unofficial API)
    final translation = await translator.translate(text, to: _selectedLanguage);
    _translatedText = translation.text;
    notifyListeners();
  }

  void clearTranslation() {
    _translatedText = '';
    _errorMessage = '';
    notifyListeners();
  }

  // final _ttsService = TTSService();

  // bool _isTranslationSpeaking = false;
  // bool get isTranslationSpeaking => _isTranslationSpeaking;

  // TranslationProvider() {
  //   _ttsService.onSpeakingChanged = (speaking) {
  //     _isTranslationSpeaking = speaking;
  //     notifyListeners();
  //   };
  // }

  // Future<void> speakTranslatedText(String text, String langCode) async {
  //   await _ttsService.speak(text, langCode: langCode);
  // }

  // bool _isFromSpeaking = false;
  // bool get isFromSpeaking => _isFromSpeaking;

  // Future<void> speakFromText(String text, String langCode) async {
  //   await _ttsService.speak(text, langCode: langCode);
  // }

  // Future<void> stopSpeaking() async {
  //   await _ttsService.stop();
  // }

  final _ttsService = TTSService();

  bool _isSpeaking = false;
  String? _speakingContext; // "from" or "translation"

  bool get isSpeaking => _isSpeaking;
  String? get speakingContext => _speakingContext;

  TranslationProvider() {
    _ttsService.onSpeakingChanged = (speaking) {
      _isSpeaking = speaking;

      // If speaking stopped, clear the context
      if (!speaking) {
        _speakingContext = null;
      }

      notifyListeners();
    };
  }

  Future<void> speakFromText(String text, String langCode) async {
    await stopSpeaking();
    _speakingContext = "from";
    await _ttsService.speak(text, langCode: langCode);
  }

  Future<void> speakTranslatedText(String text, String langCode) async {
    await stopSpeaking();
    _speakingContext = "translation";
    await _ttsService.speak(text, langCode: langCode);
  }

  Future<void> stop() async {
    await _ttsService.stop();
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stop();
    _speakingContext = null;
  }
}
