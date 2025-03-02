import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kidia/src/features/ai/data/services/openai_service.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:kidia/src/core/constants/palette.dart';
// Asegúrate de tener la conexión a Supabase ya configurada
// import 'package:supabase_flutter/supabase_flutter.dart';

class LenguajePage extends StatefulWidget {
  const LenguajePage({super.key});

  @override
  State<LenguajePage> createState() => _LenguajePageState();
}

class _LenguajePageState extends State<LenguajePage> {
  final OpenAIService openAIService = OpenAIService(
      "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");
  late final AuthProvider authProvider;
  final supabase = Supabase.instance.client;
  late PageController _pageController;
  late FlutterTts _flutterTts;
  late stt.SpeechToText _speech;

  double _soundLevel = 0.0;
  List<String> _frases = [];
  bool _isLoadingIA = true;
  bool _isListening = false;
  bool _alreadySuccess = false;

  String _recognizedWords = "";
  int _currentIndex = 0;
  int _attempts = 0; // se reinicia en cada actividad

  // Variable para almacenar los registros de cada actividad.
  // Cada registro es: [ "Educacional", porcentaje, timestamp ]
  List<List<dynamic>> _activities = [];
  // Variable para guardar la máxima similitud obtenida en la actividad actual.
  double _maxSimilarity = 0.0;

  @override
  void initState() {
    super.initState();
    authProvider = sl<AuthProvider>();
    _pageController = PageController();
    _flutterTts = FlutterTts();
    _speech = stt.SpeechToText();
    _initFrasesIA();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initFrasesIA() async {
    setState(() => _isLoadingIA = true);
    final frasesIA = await _generateBasicLanguageWords();
    setState(() {
      _frases = frasesIA;
      _isLoadingIA = false;
    });
  }

  Future<List<String>> _generateBasicLanguageWords() async {
    final prompt = """
      Evita estas palabras: [Jugar, Comer, Baño, Dormir, Ayuda, Agua, Amigos, Escuela].
      Genera 7 palabras o frases (máx. 2 palabras, en español) muy básicas, 
      ideales para pacientes con autismo de 4 a 8 años, de forma aleatoria y sin repetir. 
      Ejemplos: ["Hola", "Papá", "Gracias"]. 
      Responde únicamente en JSON con un array de strings, sin texto adicional.
    """;
    final response = await openAIService.generateTherapySuggestions(prompt);
    print(response);
    // Asumimos que response es un JSON array de strings.
    return response.map((e) => e.toString()).toList();
  }

  Future<void> _speakPhrase(String phrase) async {
    await _flutterTts.setLanguage("es-ES");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(phrase);
  }

  Future<void> _startListening() async {
    _alreadySuccess = false;
    _maxSimilarity = 0.0; // reiniciamos para la actividad actual
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == "done") {
          setState(() => _isListening = false);
          _speech.stop();
          _checkFinalSpeech();
        }
      },
      onError: (error) {
        _speech.stop();
        _checkFinalSpeech();
        debugPrint("STT Error: $error");
      },
    );
    if (available) {
      setState(() {
        _isListening = true;
        _recognizedWords = "";
        _soundLevel = 0.0;
      });
      await _speech.listen(
        onResult: (result) {
          setState(() {
            _recognizedWords = result.recognizedWords;
            double similarity = _calcSimilarity(
                _frases[_currentIndex].toLowerCase().trim(),
                _recognizedWords.toLowerCase().trim());
            if (similarity > _maxSimilarity) {
              _maxSimilarity = similarity;
            }
          });
          _compareSpeechRealtime();
        },
        onSoundLevelChange: (level) {
          setState(() {
            _soundLevel = max(0.0, min(level / 30.0, 1.0));
          });
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
        localeId: "es_ES",
      );
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    _checkFinalSpeech();
  }

  void _compareSpeechRealtime() {
    if (_alreadySuccess || _frases.isEmpty) return;
    final original = _frases[_currentIndex].toLowerCase().trim();
    final recognized = _recognizedWords.toLowerCase().trim();
    final similarity = _calcSimilarity(original, recognized);
    print(similarity);
    if (similarity > 0.6) {
      _alreadySuccess = true;
      _showSuccessDialog();
    }
  }

  void _checkFinalSpeech() {
    if (_alreadySuccess) return;
    final original = _frases[_currentIndex].toLowerCase().trim();
    final recognized = _recognizedWords.toLowerCase().trim();
    final similarity = _calcSimilarity(original, recognized);
    print(similarity);
    if (similarity > 0.6) {
      _alreadySuccess = true;
      _showSuccessDialog();
    } else {
      _attempts++;
      if (_attempts < 3) {
        _showFailDialog(similarity);
      } else {
        _showFailDialog(similarity);
        Future.delayed(const Duration(seconds: 2), () {
          _goToNext();
        });
      }
    }
  }

  double _calcSimilarity(String original, String recognized) {
    final origWords = original.split(" ");
    final recWords = recognized.split(" ");
    if (origWords.isEmpty) return 0.0;
    int matches = 0;
    for (var w in origWords) {
      if (recWords.contains(w)) {
        matches++;
      }
    }
    return matches / origWords.length;
  }

  void _showSuccessDialog() {
    if (_isListening) {
      _speech.stop();
      _isListening = false;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("¡Excelente!"),
        content: const Text("Pronunciación correcta."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _goToNext();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showFailDialog(double similarity) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("¡Tu puedes!"),
        content: const Text("Vas bien. ¡Sigue intentando!"),
        backgroundColor: Colors.green.shade50,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _recognizedWords = "Yo puedo!";
              });
              Navigator.of(ctx).pop();
            },
            child: const Text("Reintentar"),
          ),
        ],
      ),
    );
  }

  /// Calcula el puntaje en base al número de intentos.
  /// 1 intento → 100, 2 intentos → 66, 3 intentos → 33.
  double _calculateScore() {
    if (_attempts == 0) return 100.0;
    if (_attempts == 1) return 66.0;
    return 33.0;
  }

  /// Cuando se termina una actividad, se guarda el resultado en _activities.
  /// El registro contiene:
  ///   [ "Educacional", porcentaje_acierto, timestamp ]
  /// Al finalizar una actividad, se guarda el registro y se reinician las variables.
  void _goToNext() async {
    print(_attempts);
    double score = _calculateScore();

    if (_currentIndex < _frases.length - 1) {
      _activities.add([
        "Lenguaje", // Nombre del área
        score, // Puntuación final (en escala 0-100)
        DateTime.now().millisecondsSinceEpoch,
      ]);
      _pageController.animateToPage(
        _currentIndex + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ); // Guardamos el registro en _activities.
      setState(() {
        _attempts = 0;
        _currentIndex++;
        _recognizedWords = "";
        _soundLevel = 0.0;
        _maxSimilarity = 0.0;
      });
      print(_activities);
    } else {
      // Se completaron todas las actividades; guardamos en Supabase y navegamos a HomePage.
      await _saveActivitiesToSupabase();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("¡Felicidades!"),
          content: const Text("Has completado todas las frases de Lenguaje."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); // Cierra el diálogo.
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PatientHomePage()),
                );
              },
              child: const Text("OK"),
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

    Map<String, dynamic>? existingData =
        existingResponse as Map<String, dynamic>?;

    // Debido a que la columna 'activities' está almacenada como array de string en Supabase,
    // la parseamos si viene en formato String (por ejemplo, un JSON string).
    List<dynamic> currentActivities = [];
    if (existingData != null && existingData.containsKey('activities')) {
      var activitiesValue = existingData['activities'];
      if (activitiesValue is String) {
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

    // Concatenamos lo existente con lo nuevo.
    final List<dynamic> updatedActivities = [
      ...currentActivities,
      ..._activities
    ];

    // Actualizamos la columna 'activities'. Se envía como JSON string.
    final response = await supabase
        .from('profiles')
        .update({'activities': jsonEncode(updatedActivities)})
        .eq('id', userId)
        .select();

    if (response.isEmpty) {
      print("Error al guardar actividades: No se actualizó ninguna fila.");
    } else {
      print("✅ Actividades guardadas correctamente en Supabase.");
    }
  }

  // --- UI de la página de Lenguaje ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(width: 8),
            Text(
              'Lenguaje IA',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Palette.primaryColor,
      ),
      body: _isLoadingIA
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // Fondo degradado sutil
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.white, Color(0xffB3E5FC)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                // Contenido
                PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _frases.length,
                  itemBuilder: (context, index) {
                    final frase = _frases[index];
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildInstructions(),
                            const SizedBox(height: 20),
                            _buildOpenAICard(frase),
                            const SizedBox(height: 30),
                            _buildRecordButton(),
                            const SizedBox(height: 20),
                            _buildRecognizedText(),
                            const Spacer(),
                            _buildDotsIndicator(index),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildInstructions() {
    return const Padding(
      padding: EdgeInsets.all(14),
      child: Text(
        "INSTRUCCIONES:\n\n1) Escucha la frase presionando \"Escuchar\".\n2) Presiona \"Grabar\" y di la frase.\n3) Si la pronuncias bien, pasarás a la siguiente frase!",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildOpenAICard(String frase) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3E3F4B),
            Color(0xFF434454),
          ],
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    "assets/images/logo/open_ai_logo.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  frase,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: () => _speakPhrase(frase),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00A67E),
                      Color(0xFF00C58C),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.volume_up, color: Colors.white, size: 26),
                    SizedBox(width: 8),
                    Text(
                      "Escuchar",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Powered by OpenAI",
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton() {
    final color = _isListening ? Colors.red.shade700 : Colors.red;
    return Container(
      width: double.infinity,
      height: 70,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: _isListening ? _stopListening : _startListening,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isListening ? Icons.mic_off : Icons.mic,
                  size: 38,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Text(
                  _isListening ? "Detener" : "Grabar",
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
          if (_isListening)
            Positioned(
              right: 20,
              child: _buildSmallAudioBubble(),
            ),
        ],
      ),
    );
  }

  Widget _buildSmallAudioBubble() {
    final scaleFactor = 1 + (_soundLevel * 2.0);
    final clamped = scaleFactor.clamp(1.0, 2.0);
    return Transform.scale(
      scale: clamped,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildRecognizedText() {
    final textToShow = _recognizedWords.isEmpty
        ? "Presiona el botón y repite"
        : "Has dicho:\n$_recognizedWords";
    return Text(
      textToShow,
      style: const TextStyle(fontSize: 16),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDotsIndicator(int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_frases.length, (i) {
        final isActive = i == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 14 : 10,
          height: isActive ? 14 : 10,
          decoration: BoxDecoration(
            color: isActive ? Palette.primaryColor : Colors.grey,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}
