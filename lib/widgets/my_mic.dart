import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class MyMic extends StatefulWidget {
  final Function(String) onResult;
  final Color color;
  final Color bgColor;
  final double size;
  final Color glowColor;
  final int listeningDuration;
  final int pauseDuration;

  const MyMic({
    Key? key,
    required this.onResult,
    required this.color,
    required this.size,
    required this.glowColor,
    required this.bgColor,
    this.listeningDuration = 10,
    this.pauseDuration = 3,
  }) : super(key: key);

  @override
  State<MyMic> createState() => _MyMicState();
}

class _MyMicState extends State<MyMic> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _isAvailable = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    // _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    _isAvailable = await _speech.initialize(
      onStatus: _onSpeechStatus,
      onError: _onSpeechError,
    );
    setState(() {});
  }

  void _listen() async {
    await _initializeSpeech();
    if (!_isListening && _isAvailable) {
      setState(() {
        _isListening = true;
      });

      await _speech.listen(
        onResult: (val) {
          if (val.finalResult) {
            _stopSpeech();
            widget.onResult(val.recognizedWords);
          }
        },
        listenFor: Duration(seconds: widget.listeningDuration),
        pauseFor: Duration(seconds: widget.pauseDuration),
        onSoundLevelChange: (level) => print("Sound level: $level"),
        listenOptions: stt.SpeechListenOptions(cancelOnError: true),
      );

      // Check listening state in a loop to handle continuous listening
      while (_isListening && _isAvailable) {
        if (!_speech.isListening) {
          setState(() {
            _isListening = false;
          });
          _initializeSpeech(); // Reinitialize if needed
        }
        await Future.delayed(const Duration(
            milliseconds: 500)); // Small delay to avoid rapid rechecking
      }
    } else {
      _stopSpeech();
    }
  }
  // void _listen() async {
  //   await _initializeSpeech();
  //   if (!_isListening && _isAvailable) {
  //     setState(() {
  //       _isListening = true;
  //     });
  //
  //     await _speech.listen(
  //       onResult: (val) {
  //         if (val.hasConfidenceRating && val.confidence > 0) {
  //           widget.onResult(val.recognizedWords);
  //         }
  //       },
  //       onSoundLevelChange: (level) => print("Sound level: $level"),
  //       listenOptions: stt.SpeechListenOptions(
  //         cancelOnError: true,
  //         partialResults: true,
  //       ),
  //     );
  //
  //     // Continuously monitor listening state
  //     while (_isListening && _isAvailable) {
  //       if (!_speech.isListening) {
  //         print("Speech recognition stopped, restarting...");
  //         await Future.delayed(const Duration(milliseconds: 500));
  //         _speech.listen(onResult: (val) {
  //           if (val.hasConfidenceRating && val.confidence > 0) {
  //             widget.onResult(val.recognizedWords);
  //           }
  //         });
  //       }
  //       await Future.delayed(const Duration(milliseconds: 300));
  //     }
  //   }
  // }

  void _stopSpeech() {
    if (mounted) {
      setState(() {
        _isListening = false;
      });
    }
    _speech.stop();
  }

  void _onSpeechStatus(String status) {
    if (status == 'notListening' || status == 'done') {
      _stopSpeech();
    }
  }

  void _onSpeechError(dynamic error) {
    print("Speech Error: $error");
    _stopSpeech();
  }

  // void _stopSpeech() {
  //   if (mounted) {
  //     setState(() {
  //       _isListening = false;
  //     });
  //   }
  //   _speech.stop();
  // }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 6,
        ),
        GestureDetector(
          onTap: _listen,
          child: Semantics(
            label: 'Microphone button',
            hint: _isListening
                ? 'Tap to stop listening'
                : 'Tap to start listening',
            child: AvatarGlow(
              glowColor: _isListening ? widget.glowColor : widget.bgColor,
              animate: _isListening,
              duration: const Duration(milliseconds: 2000),
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                size: widget.size,
                color: widget.color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
