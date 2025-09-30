import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/animated_ai_loader.dart';
import 'package:kidia/src/core/services/openai_service.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/language/presentation/widgets/typewriter_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  final OpenAIService openAIService = OpenAIService(
      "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");
  late final AuthProvider authProvider;
  final SupabaseClient supabase = Supabase.instance.client;
  late PageController _pageController;
  late FlutterTts _flutterTts;
  late stt.SpeechToText _speech;

  double _soundLevel = 0.0;
  List<String> _phrases = [];
  bool _isLoadingIA = true;
  bool _isListening = false;
  bool _alreadySuccess = false;

  String _recognizedWords = "";
  int _currentIndex = 0;
  int _attempts = 0;
  List<List<dynamic>> _activities = [];
  double _maxSimilarity = 0.0;

  @override
  void initState() {
    super.initState();
    authProvider = sl<AuthProvider>();
    _pageController = PageController();
    _flutterTts = FlutterTts();
    _speech = stt.SpeechToText();
    _initPhrases();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initPhrases() async {
    setState(() => _isLoadingIA = true);
    final phrasesFromAI = await _generateBasicLanguageWords();
    setState(() {
      _phrases = phrasesFromAI;
      _isLoadingIA = false;
    });
  }

  Future<List<String>> _generateBasicLanguageWords() async {
    final prompt = """
      Avoid these words: [Play, Eat, Bathroom, Sleep, Help, Water, Friends, School].
      Generate 7 very basic words or phrases (max. 2 words each), ideal for autistic patients aged 4–8, chosen at random without repetition.
      Examples: ["Hello", "Daddy", "Thank you", all the posible words in the dictionary, choose].
      Respond only in JSON with an array of strings, with no additional text.
    """;
    final response = await openAIService.generateTherapySuggestions(prompt);
    // Se asume que la respuesta es un array JSON.
    return response.map((e) => e.toString()).toList();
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
    double score = _calculateScore();
    if (_currentIndex < _phrases.length - 1) {
      _activities.add([
        "Lenguaje",
        score,
        DateTime.now().millisecondsSinceEpoch,
      ]);
      _pageController.animateToPage(
        _currentIndex + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _attempts = 0;
        _currentIndex++;
        _recognizedWords = "";
        _soundLevel = 0.0;
        _maxSimilarity = 0.0;
      });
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
    final existingResponse = await supabase
        .from('user_progress_profiles')
        .select('activities')
        .eq('id', userId)
        .single();

    Map<String, dynamic>? existingData =
        existingResponse as Map<String, dynamic>?;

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

    final List<Map<String, dynamic>> updatedActivities = [
      ...currentActivities,
      ..._activities.map((e) => {
            'area': e[0],
            'score': e[1],
            'timestamp': e[2],
          }),
    ];

    final response = await supabase
        .from('user_progress_profiles')
        .update({'activities': updatedActivities})
        .eq('id', userId)
        .select();

    if (response.isEmpty) {
      print("Error al guardar actividades: No se actualizó ninguna fila.");
    } else {
      print("Actividades guardadas correctamente en Supabase.");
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
                  child: Image.asset("assets/images/logo/open_ai_logo.png",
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
              "powered_by_openai".tr(),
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
              Icons.auto_awesome,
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
      body: _isLoadingIA
          ? const AnimatedAILoader(
              imagePath: 'assets/images/logo/opeai_logo.png',
            )
          : Stack(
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
                  itemBuilder: (context, index) {
                    final frase = _phrases[index];
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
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
            ),
    );
  }
}
