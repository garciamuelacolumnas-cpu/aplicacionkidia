import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  TtsService() {
    // configuración inicial (idioma, pitch, velocidad…)
    _tts.setLanguage("tts_language".tr());
    _tts.setPitch(1.0);
    _tts.setSpeechRate(0.9);
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
