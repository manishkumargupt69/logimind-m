import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class ChatSpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;

  VoidCallback? _onStatusDone;
  Function(dynamic error)? _onError;

  Future<bool> startListening({
    required Function(String text, bool isFinal) onResult,
    VoidCallback? onStatusDone,
    Function(dynamic error)? onError,
  }) async {
    _onStatusDone = onStatusDone;
    _onError = onError;

    if (!_isInitialized || !_speechToText.isAvailable) {
      try {
        _isInitialized = await _speechToText.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              _onStatusDone?.call();
            }
          },
          onError: (error) => _onError?.call(error),
        );
      } catch (e) {
        debugPrint("ChatSpeechService init error: $e");
        _isInitialized = false;
      }
    }

    if (_isInitialized && _speechToText.isAvailable) {
      _speechToText.listen(
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
      return true;
    }
    return false;
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
  }
}
