import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/animated_ai_loader.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/language/presentation/widgets/typewriter_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';

class OfflineLanguagePage extends StatefulWidget {
  const OfflineLanguagePage({super.key});

  @override
  State<OfflineLanguagePage> createState() => _OfflineLanguagePageState();
}

class _OfflineLanguagePageState extends State<OfflineLanguagePage> {
  late final AuthProvider authProvider;
  final SupabaseClient supabase = Supabase.instance.client;
  late PageController _pageController;
  late FlutterTts _flutterTts;
  late stt.SpeechToText _speech;

  double _soundLevel = 0.0;
  List<String> _phrases = [];
  bool _isLoading = true;
  bool _isListening = false;
  bool _alreadySuccess = false;

  String _recognizedWords = "";
  int _currentIndex = 0;
  int _attempts = 0;
  List<List<dynamic>> _activities = [];
  double _maxSimilarity = 0.0;
  late DateTime _loadStartTime;
  bool _minLoadingTimeReached = false;

  @override
  void initState() {
    super.initState();
    _loadStartTime = DateTime.now();
    authProvider = sl<AuthProvider>();
    _pageController = PageController();
    _flutterTts = FlutterTts();
    _speech = stt.SpeechToText();
    _loadPhrases();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPhrases() async {
    setState(() => _isLoading = true);
    _minLoadingTimeReached = false;

    // Iniciar temporizador para el mínimo de 3 segundos
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _minLoadingTimeReached = true);
      }
    });

    try {
      final jsonString =
          await rootBundle.loadString('assets/models/language_offline.json');
      final data = json.decode(jsonString) as List;
      final random = Random();

      final allPhrases =
          data.expand((list) => (list as List).cast<String>()).toList();
      allPhrases.shuffle(random);
      _phrases = allPhrases.take(7).toList();
    } catch (e) {
      _phrases = ["Hello", "Mom", "Please", "Thank you", "Water", "Yes", "No"];
      debugPrint("Error loading phrases: $e");
    }

    // Esperar al menos 3 segundos antes de ocultar el loading
    final loadDuration = DateTime.now().difference(_loadStartTime);
    if (loadDuration < const Duration(seconds: 3)) {
      await Future.delayed(const Duration(seconds: 3) - loadDuration);
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _speakPhrase(String phrase) async {
    await _flutterTts.setLanguage("tts_language".tr());
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
        IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      ],
    );
    await _flutterTts.speak(phrase);
  }

  Future<void> _startListening() async {
    _alreadySuccess = false;
    _maxSimilarity = 0.0;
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
        debugPrint("Speech-to-Text Error: $error");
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
              _phrases[_currentIndex].toLowerCase().trim(),
              _recognizedWords.toLowerCase().trim(),
            );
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
        localeId: "tts_language".tr(),
      );
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    _checkFinalSpeech();
  }

  void _compareSpeechRealtime() {
    if (_alreadySuccess || _phrases.isEmpty) return;
    final original = _phrases[_currentIndex].toLowerCase().trim();
    final recognized = _recognizedWords.toLowerCase().trim();
    final similarity = _calcSimilarity(original, recognized);
    if (similarity > 0.6) {
      _alreadySuccess = true;
      _showSuccessDialog();
    }
  }

  void _checkFinalSpeech() {
    if (_alreadySuccess) return;
    final original = _phrases[_currentIndex].toLowerCase().trim();
    final recognized = _recognizedWords.toLowerCase().trim();
    final similarity = _calcSimilarity(original, recognized);
    if (similarity > 0.6) {
      _alreadySuccess = true;
      _showSuccessDialog();
    } else {
      _attempts++;
      if (_attempts < 3) {
        _showFailDialog(similarity);
      } else {
        _showFailDialog(similarity);
        Future.delayed(const Duration(seconds: 2), _goToNext);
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
      setState(() => _isListening = false);
    }
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => SuccessDialog(
              onContinue: _goToNext,
              success: true,
            ));
  }

  void _showFailDialog(double similarity) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => SuccessDialog(
              onContinue: () {
                _recognizedWords = "Yo puedo!";
              },
              success: false,
            ));
  }

  double _calculateScore() {
    if (_attempts == 0) return 100.0;
    if (_attempts == 1) return 66.0;
    return 33.0;
  }

  void _goToNext() async {
    if (!mounted) return; // Verificar si el widget está montado

    double score = _calculateScore();
    if (_currentIndex < _phrases.length - 1) {
      _activities.add([
        "Lenguaje",
        score,
        DateTime.now().millisecondsSinceEpoch,
      ]);

      // Actualizar el índice primero
      setState(() {
        _currentIndex++;
        _attempts = 0;
        _recognizedWords = "";
        _soundLevel = 0.0;
        _maxSimilarity = 0.0;
      });

      // Luego animar la transición si el PageController está listo
      if (_pageController.hasClients) {
        await _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else {
      if (!mounted) return;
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

  Widget _buildOpenAICard(String frase) {
    return Container(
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
                  child: Image.asset("assets/images/logo/qwen_logo.png",
                      fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TypewriterText(
                  text: frase,
                  textStyle: const TextStyle(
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
                    colors: [Color(0xFF00A67E), Color(0xFF00C58C)],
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
                  children: [
                    const Icon(Icons.volume_up, color: Colors.white, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      "button_listen".tr(),
                      style: const TextStyle(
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
              "Qwen-Lite (1v1)",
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
                  _isListening ? "button_stop".tr() : "button_record".tr(),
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
        ? "speech_prompt".tr()
        : "${'speech_result'.tr()}\n$_recognizedWords";
    return Text(
      textToShow,
      style: const TextStyle(fontSize: 16),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDotsIndicator(int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_phrases.length, (i) {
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

  Widget _buildInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Text(
        "instructions_speech".tr(),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              "language_ai".tr(),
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
      body: _isLoading ? _buildLoadingScreen() : _buildContentScreen(),
    );
  }

  Widget _buildLoadingScreen() {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, progress, _) {
        final rotation = progress * 2 * pi;
        final opacity = 0.3 + (0.7 * progress);
        final isSquare = progress >= 0.5;
        final pulseFactor = 1.0 + 0.5 * (1 - (progress - 0.5).abs() * 2);
        final outerSize = 100.0 * pulseFactor;
        final outerOpacity = 0.2 + 0.3 * (1 - (progress - 0.5).abs() * 2);

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: outerOpacity,
                    child: Container(
                      width: outerSize,
                      height: outerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 4,
                          color: Color(0xFF7056FF),
                        ),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: rotation,
                    child: Opacity(
                      opacity: opacity,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape:
                              isSquare ? BoxShape.rectangle : BoxShape.circle,
                          border: Border.all(
                            width: 6,
                            color:
                                Theme.of(context).primaryColor.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/images/logo/qwen_logo.png',
                    width: 60,
                    height: 60,
                    errorBuilder: (ctx, err, st) => const Icon(Icons.smart_toy,
                        size: 60, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                "Creating with Offline AI", // Texto modificado
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final dotProg = (progress + i * 0.33) % 1.0;
                  final dotSize = 8 + (dotProg * 4);
                  final dotOpacity = 0.3 + (dotProg * 0.7);
                  return Container(
                    width: dotSize,
                    height: dotSize,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .primaryColor
                          .withOpacity(dotOpacity),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContentScreen() {
    return Stack(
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
          itemCount: _phrases.length,
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final frase = _phrases[index];
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildInstructions(),
                    const SizedBox(height: 20),
                    _buildOpenAICard(frase),
                    const SizedBox(height: 30),
                    _buildRecordButton(),
                    const SizedBox(height: 60),
                    _buildRecognizedText(),
                    const SizedBox(height: 60),
                    _buildDotsIndicator(index),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
