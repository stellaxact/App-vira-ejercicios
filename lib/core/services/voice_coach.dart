import 'package:flutter_tts/flutter_tts.dart';

/// Entrenador por voz: dice en español qué ejercicio sigue y cuánto falta.
class VoiceCoach {
  FlutterTts? _tts;
  Future<FlutterTts?>? _initializing;
  int _request = 0;
  bool enabled = true;

  Future<FlutterTts?> _initialize() async {
    try {
      final tts = FlutterTts();
      await tts.setLanguage('es-ES');
      await tts.setSpeechRate(0.48);
      await tts.setVolume(1.0);
      _tts = tts;
      return tts;
    } catch (_) {
      return null;
    }
  }

  Future<void> say(String text) async {
    if (!enabled) return;
    final request = ++_request;
    try {
      final tts = _tts ?? await (_initializing ??= _initialize());
      if (tts == null || !enabled || request != _request) return;
      await tts.stop();
      if (!enabled || request != _request) return;
      await tts.speak(text);
    } catch (_) {
      // Sin voz disponible (por ejemplo en pruebas): la app sigue igual.
    }
  }

  Future<void> stop() async {
    _request++;
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
