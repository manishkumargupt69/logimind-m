import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ChatTtsService {
  final FlutterTts _flutterTts = FlutterTts();

  Future<void> initTts({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required Function(dynamic error) onError,
  }) async {
    await _flutterTts.setLanguage("en-IN");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(onStart);
    _flutterTts.setCompletionHandler(onComplete);
    _flutterTts.setErrorHandler(onError);
  }

  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
