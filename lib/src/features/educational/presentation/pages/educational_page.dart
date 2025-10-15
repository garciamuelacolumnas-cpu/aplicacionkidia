import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kidia/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/educational/domain/controllers/letter_drawing_controller.dart';
import 'package:kidia/src/features/educational/presentation/widgets/drawing_painter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart'; // Página principal

class EducationalPage extends StatefulWidget {
  const EducationalPage({super.key});

  @override
  State<EducationalPage> createState() => _EducationalPageState();
}

final GlobalKey paintKey = GlobalKey();

class _EducationalPageState extends State<EducationalPage>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final TabController _tabController; // Declaración de TabController
  late final AuthProvider authProvider;
  final SupabaseClient supabase = Supabase.instance.client;

  // Rutas de imágenes guía (ej. letter_a.png, letter_e.png, etc.)
  final List<String> letterImagePaths = [
    'assets/images/activity/letter_a.png',
    'assets/images/activity/letter_e.png',
    'assets/images/activity/letter_i.png',
    'assets/images/activity/letter_o.png',
    'assets/images/activity/letter_u.png',
  ];

  int _currentIndex = 0;
  int _attempts = 0;
  List<Offset> points = [];
  bool _isProcessing = false;

  // Almacena los registros de actividad, ej. ["Educacional", score, timestamp]
  final List<List<dynamic>> _activities = [];

  // Inyección de dependencias
  late final FlutterTts flutterTts;
  late final LetterDrawingController drawingController;

  late final AudioPlayer _tracePlayer;
  bool _soundEnabled = true;
  int _traceChoice = 0;

  static const _kEnabledKey = 'soundEnabled';
  static const _kTracePencilKey = 'soundPencilChoice';

  static const _traceSounds = [
    'sounds/success1.mp3',
    'sounds/success2.mp3',
    'sounds/success3.mp3',
    'sounds/success4.mp3',
    'sounds/writing1.mp3',
  ];

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 2, vsync: this); // Inicializa TabController
    authProvider = sl<AuthProvider>();
    flutterTts = FlutterTts();
    drawingController = LetterDrawingController();
    drawingController.initialize(); // Pre-carga el modelo de ML Kit.

    _tracePlayer = AudioPlayer()
      ..setReleaseMode(ReleaseMode.loop)
      ..setVolume(1.0);

    _loadTracePrefs();

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        FocusScope.of(context).unfocus();
      }
    });
  }

  Future<void> _loadTracePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool(_kEnabledKey) ?? true;
      _traceChoice = prefs.getInt(_kTracePencilKey) ?? 4;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tracePlayer.dispose();
    _tabController.dispose(); // Dispone TabController
    drawingController.dispose();
    super.dispose();
  }

  /// Procesa el dibujo mediante el controlador y verifica si se trazó la letra correcta.
  Future<void> _processDrawing() async {
    setState(() {
      _isProcessing = true;
    });

    await drawingController.processDrawing(points);

    if (drawingController.recognizedText.isNotEmpty) {
      _checkLetter(drawingController.recognizedText);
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

  /// Calcula el puntaje en base al número de intentos (1 intento → 100, 2 → 66, 3 → 33).
  double _calculateScore() {
    if (_attempts == 1) return 100.0;
    if (_attempts == 2) return 66.0;
    return 33.0;
  }

  /// Compara el texto reconocido con la letra esperada (extraída del nombre de la imagen).
  void _checkLetter(String recognizedText) {
    String fileName =
        letterImagePaths[_currentIndex].split('/').last.split('.').first;
    String expectedLetter = fileName.replaceAll('letter_', '').toUpperCase();

    if (recognizedText.toUpperCase().contains(expectedLetter)) {
      double score = _calculateScore();
      int timestamp = DateTime.now().millisecondsSinceEpoch;
      _activities.add(["Educacional", score, timestamp]);
      _showSuccessDialog();
    } else {
      _attempts++;
      if (_attempts < 3) {
        _showFailDialog("Vas bien. ¡Sigue intentando!");
      } else {
        _showFailDialog("Excelente. Pasemos a la siguiente letra.");
        int timestamp = DateTime.now().millisecondsSinceEpoch;
        _activities.add(["Educacional", 0, timestamp]);
        Future.delayed(const Duration(seconds: 2), _goToNext);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => SuccessDialog(
        onContinue: _goToNext,
        success: true,
      ),
    );
  }

  void _showFailDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => SuccessDialog(
        onContinue: () {
          points.clear();
        },
        success: false,
      ),
    );
  }

  Future<void> _goToNext() async {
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
      await _saveActivitiesToSupabase();
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => FinalAreaCompletionDialog(
          onContinue: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const PatientHomePage()),
            );
          },
        ),
      );
    }
  }

  Future<void> _saveActivitiesToSupabase() async {
    await authProvider.checkCurrentUser();
    final String userId = authProvider.currentUser!.id;

    // 1. Obtener las actividades actuales del usuario.
    final existingResponse = await supabase
        .from('user_progress_profiles')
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
    final List<Map<String, dynamic>> updatedActivities = [
      ...currentActivities,
      ..._activities.map((e) => {
            'area': e[0],
            'score': e[1],
            'timestamp': e[2],
          }),
    ];

    // 2. Actualizar la columna 'activities' con el array combinado.
    // Dado que la columna espera un String, lo codificamos en JSON.
    final response = await supabase
        .from('user_progress_profiles')
        .update({'activities': updatedActivities}).eq('id', userId);

    // La respuesta ya es un Map (PostgrestMap). No tiene getters 'data' o 'error'.
    Map<String, dynamic>? resMap = response as Map<String, dynamic>?;

    if (resMap == null || resMap.containsKey('error')) {
      final errorMessage = resMap?['error'] ?? 'Respuesta nula';
      print("Error al guardar actividades: $errorMessage");
    } else {
      print("Actividades guardadas correctamente en Supabase.");
    }
  }

  /// Área de dibujo con imagen guía.
  Widget _buildDrawingArea() {
    return Container(
      width: 300,
      height: 300,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.3,
              child: Image.asset(
                letterImagePaths[_currentIndex],
                fit: BoxFit.contain,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: Colors.black, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: GestureDetector(
              key: paintKey,
              behavior: HitTestBehavior.opaque,
              onVerticalDragDown: (_) {},
              onVerticalDragStart: (_) async {
                if (_soundEnabled) {
                  await _tracePlayer.play(
                    AssetSource(_traceSounds[_traceChoice]),
                  );
                }
              },
              onVerticalDragUpdate: (details) {
                final box = paintKey.currentContext!.findRenderObject() as RenderBox;
                final local = box.globalToLocal(details.globalPosition);
                setState(() {
                  points.add(local);
                });
              },
              onVerticalDragEnd: (_) async {
                if (_soundEnabled) {
                  await _tracePlayer.stop();
                }
                points.add(Offset.zero);
              },
              onPanStart: (_) async {
                if (_soundEnabled) {
                  await _tracePlayer.play(
                    AssetSource(_traceSounds[_traceChoice]),
                  );
                }
              },
              onPanUpdate: (details) async {
                setState(() {
                  points.add(details.localPosition);
                });
              },
              onPanEnd: (details) async {
                if (_soundEnabled) {
                  await _tracePlayer.stop();
                }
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

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Text(
        "instructions_ocr".tr(),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    );
  }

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
              SnackBar(content: Text('snackbar_draw_first'.tr())),
            );
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFB3E5FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26, blurRadius: 8, offset: Offset(4, 8))
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: Image.asset("assets/images/logo/ml_kit_logo.png",
                    fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Text(
                "finish".tr(),
                style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'educational_ai'.tr(),
              style: const TextStyle(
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
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, Color(0xffB3E5FC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: letterImagePaths.length,
            itemBuilder: (context, index) {
              return SingleChildScrollView(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildInstructions(),
                      const SizedBox(height: 15),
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
                                offset: Offset(0, 4))
                          ],
                        ),
                        child: Text(
                          "trace_with_style".tr(),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildDrawingArea(),
                      const SizedBox(height: 20),
                      _buildTerminarButton(),
                      const SizedBox(height: 20),
                      _buildDotsIndicator(_currentIndex),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'processing_mlkit'.tr(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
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
