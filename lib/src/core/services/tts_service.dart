import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;
  bool _isSpeaking = false;
  DateTime? _lastCall;

  TtsService() {
    _init(); // se lanza pero la lógica importante se asegura dentro
  }

  Future<void> _init() async {
    if (_initialized) return;

    // Opcional pero recomendable en iOS
    try {
      await _tts.setSharedInstance(true);
    } catch (_) {
      // Ignora en Android/web
    }

    await _tts.setLanguage("tts_language".tr());
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);

    // Esperar a que termine para no encolar lecturas
    await _tts.awaitSpeakCompletion(true);

    // En Android: modo cola FLUSH (0)
    try {
      await _tts.setQueueMode(0);
    } catch (_) {}

    // Handlers → saber si está hablando
    _tts.setStartHandler(() {
      _isSpeaking = true;
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
    });
    _tts.setCancelHandler(() {
      _isSpeaking = false;
    });
    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
    });

    _initialized = true;
  }

  Future<void> speak(String text) async {
    await _init();

    // Debounce: evitar doble tap muy rápido (300 ms)
    final now = DateTime.now();
    if (_lastCall != null &&
        now.difference(_lastCall!).inMilliseconds < 300) {
      return;
    }
    _lastCall = now;

    // Si ya está hablando, cortamos antes de reproducir otra vez
    if (_isSpeaking) {
      await _tts.stop();
      _isSpeaking = false;
    }

    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _init();
    await _tts.stop();
    _isSpeaking = false;
  }
}
