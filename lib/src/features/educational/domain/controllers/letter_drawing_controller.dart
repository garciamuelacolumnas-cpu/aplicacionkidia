import 'dart:ui';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart'
    as di;

class LetterDrawingController {
  String recognizedText = "";
  bool _modelInitialized = false;
  final di.DigitalInkRecognizerModelManager modelManager =
      di.DigitalInkRecognizerModelManager();

  /// Descarga y prepara el modelo para el idioma indicado.
  Future<void> initialize({String languageCode = "en-US"}) async {
    bool isDownloaded = await modelManager.isModelDownloaded(languageCode);
    if (!isDownloaded) {
      bool downloaded = await modelManager.downloadModel(languageCode);
      if (!downloaded) {
        throw Exception('Error al descargar el modelo para $languageCode');
      }
    }
    _modelInitialized = true;
  }

  /// Procesa el dibujo (lista de puntos) y actualiza [recognizedText] con el resultado.
  Future<void> processDrawing(List<Offset> points) async {
    if (!_modelInitialized) await initialize();

    int baseTime = DateTime.now().millisecondsSinceEpoch;
    const int timeIncrement = 5;
    int counter = 0;
    List<di.Stroke> strokes = [];
    List<di.StrokePoint> currentStroke = [];

    for (final point in points) {
      if (point == Offset.zero) {
        if (currentStroke.isNotEmpty) {
          strokes.add(di.Stroke()..points = List.from(currentStroke));
          currentStroke.clear();
        }
      } else {
        currentStroke.add(di.StrokePoint(
          x: point.dx,
          y: point.dy,
          t: baseTime + counter,
        ));
        counter += timeIncrement;
      }
    }
    if (currentStroke.isNotEmpty) {
      strokes.add(di.Stroke()..points = List.from(currentStroke));
    }

    if (strokes.isEmpty) {
      recognizedText = "";
      return;
    }

    di.Ink ink = di.Ink()..strokes = strokes;
    final digitalInkRecognizer = di.DigitalInkRecognizer(languageCode: "en-US");
    final candidates = await digitalInkRecognizer.recognize(ink);
    digitalInkRecognizer.close();
    if (candidates.isNotEmpty) {
      recognizedText = candidates.first.text;
    } else {
      recognizedText = "";
    }
  }

  void dispose() {
    // Libera recursos si es necesario.
  }
}
