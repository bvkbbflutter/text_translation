import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_translation/widgets/my_mic.dart';

import '../providers/translation_provider.dart';

class TranslationHomePage extends StatefulWidget {
  @override
  _TranslationHomePageState createState() => _TranslationHomePageState();
}

class _TranslationHomePageState extends State<TranslationHomePage> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    // Clear translation when text changes
    if (_textController.text.trim().isEmpty) {
      context.read<TranslationProvider>().clearTranslation();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _translateText() {
    final provider = context.read<TranslationProvider>();
    final text = _textController.text.trim();

    if (text.isNotEmpty) {
      provider.translateText(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Text Translator',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Source text input section
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Enter Text',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        const Spacer(),
                        MyMic(
                          onResult: (String text) {
                            setState(() {
                              _textController.text = text.trim();
                              _translateText();
                            });
                          },
                          color: Theme.of(context).colorScheme.primary,
                          size: 30,
                          glowColor: Theme.of(context).colorScheme.primary,
                          bgColor: Colors.white,
                        ),
                        Consumer<TranslationProvider>(
                          builder: (context, provider, child) {
                            if (_textController.text.isEmpty) return SizedBox();
                            return IconButton(
                              icon: Icon(
                                provider.isSpeaking &&
                                        provider.speakingContext == "from"
                                    ? Icons.stop_circle
                                    : Icons.volume_up,
                                size: 32,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () {
                                if (provider.isSpeaking) {
                                  provider.stopSpeaking();
                                } else {
                                  final selectedLang =
                                      provider.supportedLanguages.firstWhere(
                                    (lang) =>
                                        lang.code == provider.selectedLanguage,
                                  );
                                  provider.speakFromText(
                                    _textController.text,
                                    "en-US",
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    TextField(
                      controller: _textController,
                      maxLines: 6,
                      onChanged: (value) {
                        _translateText();
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter text here...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ],
                ),
              ),

              Divider(
                color: Colors.grey.shade200,
                height: 5,
              ),

              // Translation result section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Translation',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const Spacer(),
                          // Language selection
                          Consumer<TranslationProvider>(
                            builder: (context, provider, child) {
                              return Container(
                                width: w * .35,
                                height: h * .05,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButton<String>(
                                  value: provider.selectedLanguage,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  hint: const Text('Select Language'),
                                  items: provider.supportedLanguages
                                      .map((language) {
                                    return DropdownMenuItem<String>(
                                      value: language.code,
                                      child: Text(language.name),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    provider.updateLanguage(newValue);
                                    provider
                                        .translateText(_textController.text);
                                    // _selectedLanguage = newValue!;
                                  },
                                ),
                              );
                            },
                          ),

                          const SizedBox(
                            width: 5,
                          ),

                          Consumer<TranslationProvider>(
                            builder: (context, provider, child) {
                              if (provider.translatedText.isEmpty) {
                                return const SizedBox();
                              }

                              return IconButton(
                                icon: Icon(
                                  provider.isSpeaking &&
                                          provider.speakingContext ==
                                              "translation"
                                      ? Icons
                                          .stop_circle // show stop if speaking
                                      : Icons
                                          .volume_up, // show speaker otherwise
                                  size: 32,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                onPressed: () {
                                  if (provider.isSpeaking) {
                                    provider.stopSpeaking();
                                  } else {
                                    final selectedLang =
                                        provider.supportedLanguages.firstWhere(
                                      (lang) =>
                                          lang.code ==
                                          provider.selectedLanguage,
                                    );
                                    provider.speakTranslatedText(
                                      provider.translatedText,
                                      selectedLang.ttsCode,
                                    );
                                  }
                                },
                              );
                            },
                          )
                        ],
                      ),
                      const SizedBox(height: 5),
                      Expanded(
                        child: Consumer<TranslationProvider>(
                          builder: (context, provider, child) {
                            if (provider.isLoading) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const CircularProgressIndicator(),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Translating...',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (provider.errorMessage.isNotEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                      size: 48,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      provider.errorMessage,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onErrorContainer,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (provider.translatedText.isEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outline
                                        .withOpacity(0.5),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'Translated text will appear here...',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontStyle: FontStyle.italic,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }

                            return Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: SingleChildScrollView(
                                child: Text(
                                  provider.translatedText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        height: 1.5,
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
