import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart'
    as di;
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LetterDrawingPage extends StatefulWidget {
  const LetterDrawingPage({super.key});

  @override
  State<LetterDrawingPage> createState() => _LetterDrawingPageState();
}

class _LetterDrawingPageState extends State<LetterDrawingPage> {
  final PageController _pageController = PageController();
  late final AuthProvider authProvider;
  // Lista de rutas de imágenes guía (cada imagen debe tener el nombre "letter_x.png")
  final List<String> letterImagePaths = [
    'assets/images/activity/letter_a.png',
    'assets/images/activity/letter_e.png',
    'assets/images/activity/letter_i.png',
    'assets/images/activity/letter_o.png',
    'assets/images/activity/letter_u.png',
  ];

  // Índice de actividad actual y contador de intentos para la letra actual.
  int _currentIndex = 0;
  int _attempts = 0; // se reinicia en cada actividad

  // Lista de puntos del trazo
  List<Offset> points = [];
  bool _isProcessing = false;

  // Variable para almacenar los datos de las actividades.
  // Cada registro es de la forma: [ "Educacional", score, timestamp ]
  final List<List<dynamic>> _activities = [];

  // (Se asume que la conexión con Supabase ya está configurada)
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    authProvider = sl<AuthProvider>();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Función que procesa el dibujo utilizando Digital Ink Recognition.
  Future<void> _processDrawing() async {
    setState(() {
      _isProcessing = true;
    });

    // 1. Convertir los puntos dibujados en strokes.
    List<di.Stroke> strokes = [];
    List<di.StrokePoint> currentStroke = [];
    int baseTime = DateTime.now().millisecondsSinceEpoch;
    int timeIncrement = 5; // incremento en milisegundos para cada punto
    int counter = 0;
    for (Offset point in points) {
      if (point == Offset.zero) {
        if (currentStroke.isNotEmpty) {
          di.Stroke stroke = di.Stroke();
          stroke.points = List.from(currentStroke);
          strokes.add(stroke);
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
      di.Stroke stroke = di.Stroke();
      stroke.points = List.from(currentStroke);
      strokes.add(stroke);
    }

    // Si no hay strokes, mostramos un mensaje y salimos.
    if (strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor, traza la letra antes de terminar.')),
      );
      setState(() {
        _isProcessing = false;
      });
      return;
    }

    // Crear el objeto Ink
    di.Ink ink = di.Ink();
    ink.strokes = strokes;

    // 2. Asegurarse de que el modelo esté descargado.
    final modelManager = di.DigitalInkRecognizerModelManager();
    bool isDownloaded = await modelManager.isModelDownloaded("en-US");
    if (!isDownloaded) {
      bool downloaded = await modelManager.downloadModel("en-US");
      if (!downloaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al descargar el modelo.')),
        );
        setState(() {
          _isProcessing = false;
        });
        return;
      }
    }

    // 3. Crear el reconocedor para el idioma "en-US"
    final digitalInkRecognizer = di.DigitalInkRecognizer(languageCode: "en-US");
    final List<di.RecognitionCandidate> candidates =
        await digitalInkRecognizer.recognize(ink);
    digitalInkRecognizer.close();

    if (candidates.isNotEmpty) {
      String recognizedText = candidates.first.text;
      print("Texto reconocido: $recognizedText");
      _checkLetter(recognizedText);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No se reconoció ningún trazo. Inténtalo de nuevo.')),
      );
    }

    setState(() {
      _isProcessing = false;
    });
  }

  /// Calcula el puntaje en base al número de intentos.
  /// 1 intento → 100, 2 intentos → 66, 3 intentos → 33.
  double _calculateScore() {
    if (_attempts == 1) return 100.0;
    if (_attempts == 2) return 66.0;
    return 33.0;
  }

  /// Verifica si el texto reconocido contiene la letra esperada.
  /// Se permite hasta 3 intentos por actividad.
  void _checkLetter(String recognizedText) {
    // Extraemos la letra esperada desde el nombre de la imagen.
    String fileName =
        letterImagePaths[_currentIndex].split('/').last.split('.').first;
    String expectedLetter = fileName.replaceAll('letter_', '').toUpperCase();
    // Para este ejemplo, se espera que sea una única letra.
    if (recognizedText.toUpperCase().contains(expectedLetter)) {
      // Si es correcto, calculamos el puntaje según los intentos.
      double score = _calculateScore();
      int timestamp = DateTime.now().millisecondsSinceEpoch;
      // Almacenamos el registro: ["Educacional", score, timestamp]
      _activities.add(["Educacional", score, timestamp]);
      _showSuccessDialog();
    } else {
      _attempts++;
      if (_attempts < 3) {
        _showFailDialog("Vas bien. ¡Sigue intentando!");
      } else {
        _showFailDialog("Excelente. Pasemos a la siguiente letra.");
        // Puedes almacenar un puntaje mínimo (por ejemplo, 0) si se agotan los intentos.
        int timestamp = DateTime.now().millisecondsSinceEpoch;
        _activities.add(["Educacional", 0, timestamp]);
        Future.delayed(const Duration(seconds: 2), () {
          _goToNext();
        });
      }
    }
  }

  /// Muestra un diálogo de éxito motivador.
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.green.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "¡Bien hecho!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "¡Buen trabajo! Has trazado la letra correctamente.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _goToNext();
            },
            child: const Text("Continuar", style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  /// Muestra un diálogo de fallo con mensaje personalizado.
  void _showFailDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.red.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Inténtalo de nuevo, ¡Tu Puedes!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Reiniciamos el área de dibujo para que el usuario pueda reintentar.
              setState(() {
                points.clear();
              });
            },
            child: const Text("Reintentar", style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  /// Avanza a la siguiente actividad y, al finalizar todas, guarda los datos en Supabase.
  void _goToNext() async {
    if (_currentIndex < letterImagePaths.length - 1) {
      setState(() {
        _currentIndex++;
        _attempts = 0;
        points.clear();
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Guardar los datos en Supabase en el array "activities" del usuario.
      await _saveActivitiesToSupabase();
      // Mostrar diálogo de felicitación y, al cerrar, navegar a la página principal.
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.blue.shade50,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            "¡Felicidades!",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Has completado todas las actividades.",
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); // Cierra el diálogo.
                // Navega a la página principal.
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PatientHomePage()),
                );
              },
              child: const Text("OK", style: TextStyle(fontSize: 16)),
            )
          ],
        ),
      );
    }
  }

  Future<void> _saveActivitiesToSupabase() async {
    await authProvider.checkCurrentUser();
    final String userId = authProvider.currentUser!.id;

    // 1. Obtener las actividades actuales del usuario.
    final existingResponse = await supabase
        .from('profiles')
        .select('activities')
        .eq('id', userId)
        .single();

    // La respuesta ya es un Map, pero el valor de 'activities' puede ser un String.
    Map<String, dynamic>? existingData =
        existingResponse as Map<String, dynamic>?;

    List<dynamic> currentActivities = [];
    if (existingData != null && existingData.containsKey('activities')) {
      var activitiesValue = existingData['activities'];
      if (activitiesValue is String) {
        // Si viene como String, lo parseamos (asumiendo que es un JSON array).
        try {
          currentActivities = jsonDecode(activitiesValue) as List<dynamic>;
        } catch (e) {
          print("Error al parsear activities: $e");
          currentActivities = [];
        }
      } else if (activitiesValue is List) {
        currentActivities = activitiesValue;
      }
    }

    // Suponiendo que _activities es el array que contiene los 5 nuevos datos
    // (cada uno con 3 variables: nombre, porcentaje y timestamp),
    // concatenamos lo existente con lo nuevo.
    final List<dynamic> updatedActivities = [
      ...currentActivities,
      ..._activities
    ];

    // 2. Actualizar la columna 'activities' con el array combinado.
    // Dado que la columna espera un String, lo codificamos en JSON.
    final response = await supabase
        .from('profiles')
        .update({'activities': jsonEncode(updatedActivities)}).eq('id', userId);

    // La respuesta ya es un Map (PostgrestMap). No tiene getters 'data' o 'error'.
    Map<String, dynamic>? resMap = response as Map<String, dynamic>?;

    if (resMap == null || resMap.containsKey('error')) {
      final errorMessage = resMap?['error'] ?? 'Respuesta nula';
      print("Error al guardar actividades: $errorMessage");
    } else {
      print("Actividades guardadas correctamente en Supabase.");
    }
  }

  /// Área de dibujo con imagen guía en el fondo.
  Widget _buildDrawingArea() {
    return Container(
      width: 300,
      height: 300,
      child: Stack(
        children: [
          // Imagen guía de fondo con opacidad.
          Positioned.fill(
            child: Opacity(
              opacity: 0.3,
              child: Image.asset(
                letterImagePaths[_currentIndex],
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Área de dibujo transparente con borde.
          Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: Colors.black, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  points.add(details.localPosition);
                });
              },
              onPanEnd: (details) {
                points.add(Offset.zero);
              },
              child: CustomPaint(
                size: const Size(300, 300),
                painter: DrawingPainter(points),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Instrucciones numeradas en la parte superior.
  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: const Text(
        "Instrucciones:\n"
        "1. Observa la imagen guía.\n"
        "2. Traza la letra con precisión.\n"
        "3. Presiona 'Terminar' para evaluar tu trazo.",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Botón "Terminar" de mayor tamaño y diseño moderno.
  Widget _buildTerminarButton() {
    return Container(
      width: double.infinity,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: () {
          if (points.isNotEmpty) {
            _processDrawing();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Por favor, traza la letra primero.')),
            );
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Colors.white,
                Color(0xFFB3E5FC), // Azul pastel claro
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: const Offset(4, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: Image.asset(
                  "assets/images/logo/ml_kit_logo.png",
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Terminar",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dots de paginación.
  Widget _buildDotsIndicator(int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(letterImagePaths.length, (i) {
        final isActive = i == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 14 : 10,
          height: isActive ? 14 : 10,
          decoration: BoxDecoration(
            color: isActive ? Colors.deepPurple : Colors.grey,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  /// Construye el carrusel (PageView) de actividades.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'Educacional IA',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
        ),
        backgroundColor: Palette.primaryColor,
      ),
      body: Stack(
        children: [
          // Fondo degradado sutil.
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, Color(0xffB3E5FC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Carrusel de actividades.
          PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: letterImagePaths.length,
            itemBuilder: (context, index) {
              return Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Instrucciones numeradas.
                      _buildInstructions(),
                      const SizedBox(height: 15),
                      // Tarjeta guía: muestra la imagen de la letra con un mensaje.
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3E3F4B), Color(0xFF434454)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black87,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Text(
                          "¡Traza la letra con estilo!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 15),
                      // Área de dibujo.
                      _buildDrawingArea(),
                      const SizedBox(height: 20),
                      // Botón "Terminar" grande.
                      _buildTerminarButton(),
                      const SizedBox(height: 20),
                      // Indicador de puntos (dots).
                      _buildDotsIndicator(index),
                    ],
                  ),
                ),
              );
            },
          ),
          // Overlay de proceso.
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Procesando con ML Kit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// CustomPainter para dibujar los trazos en el canvas.
class DrawingPainter extends CustomPainter {
  final List<Offset> points;

  DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12.0;
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
