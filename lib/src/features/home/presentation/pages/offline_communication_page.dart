import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:easy_localization/easy_localization.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/animated_ai_loader.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/core/services/tts_service.dart';
import 'package:kidia/src/features/communication/presentation/widgets/typewriter_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OfflineCommunicationPage extends StatefulWidget {
  const OfflineCommunicationPage({Key? key}) : super(key: key);

  @override
  _OfflineCommunicationPageState createState() =>
      _OfflineCommunicationPageState();
}

class _OfflineCommunicationPageState extends State<OfflineCommunicationPage> {
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  bool _answered = false;
  int _currentIndex = 0;
  int _remainingAttempts = 3;
  int _attempts = 0;
  final TtsService _tts = sl<TtsService>();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Mostrar loader por 3 segundos
    await Future.delayed(const Duration(seconds: 3));

    try {
      final jsonString = await rootBundle
          .loadString('assets/models/communication_offline.json');
      final data = json.decode(jsonString) as List;

      // Mezclar las preguntas aleatoriamente
      final random = Random();
      data.shuffle(random);

      final selectedQuestions = data.take(7).toList();

      setState(() {
        _questions = List<Map<String, dynamic>>.from(selectedQuestions);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading questions: $e");
    }
  }

  Future<void> _playAudio(String text) async {
    await _tts.speak(text);
  }

  void _checkAnswer(int chosen) async {
    final correct = chosen == _questions[_currentIndex]['answerIndex'];
    final score = correct ? _calculateScore() : 0.0;

    if (correct) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => SuccessDialog(
          onContinue: _onNext,
          success: true,
        ),
      );
    } else {
      _attempts++;
      _remainingAttempts--;

      if (_remainingAttempts > 0) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            onContinue: () => setState(() => _answered = false),
            success: false,
          ),
        );
      } else {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            onContinue: _onNext,
            success: false,
          ),
        );
      }
    }

    setState(() => _answered = true);
  }

  double _calculateScore() {
    if (_attempts == 0) return 100.0;
    if (_attempts == 1) return 66.0;
    return 33.0;
  }

  void _onNext() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _remainingAttempts = 3;
        _attempts = 0;
      });
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => FinalAreaCompletionDialog(
          onContinue: () => Navigator.pop(context),
        ),
      );
    }
  }

  Widget _buildDotsIndicator(int total) {
    // Crear una lista de índices posibles
    final allIndices = List<int>.generate(total, (i) => i);

    // Mezclar los índices aleatoriamente
    final random = Random();
    allIndices.shuffle(random);

    // Tomar los primeros 7 índices (o menos si hay menos de 7 preguntas)
    final visibleIndices = allIndices.take(7).toList()
      ..sort(); // Ordenarlos para que aparezcan en orden

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(visibleIndices.length, (i) {
        final index = visibleIndices[i];
        final isActive = index == _currentIndex;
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Palette.primaryColor,
          elevation: 0,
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
                'communication_ai'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: FutureBuilder(
          future: Future.delayed(const Duration(seconds: 3)),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return TweenAnimationBuilder(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(seconds: 2),
                builder: (context, progress, _) {
                  final rotation = progress * 2 * pi;
                  final opacity = 0.3 + (0.7 * progress);
                  final isSquare = progress >= 0.5;
                  final pulseFactor =
                      1.0 + 0.5 * (1 - (progress - 0.5).abs() * 2);
                  final outerSize = 100.0 * pulseFactor;
                  final outerOpacity =
                      0.2 + 0.3 * (1 - (progress - 0.5).abs() * 2);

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
                                    shape: isSquare
                                        ? BoxShape.rectangle
                                        : BoxShape.circle,
                                    border: Border.all(
                                      width: 6,
                                      color:
                                          Palette.primaryColor.withOpacity(0.6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Image.asset(
                              'assets/images/logo/qwen_logo.png',
                              width: 60,
                              height: 60,
                              errorBuilder: (ctx, err, st) => const Icon(
                                  Icons.smart_toy,
                                  size: 60,
                                  color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Creating with Offline AI", // Texto modificado
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Palette.primaryColor,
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
                                color: Palette.primaryColor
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
            return Container(); // Este return no se ejecutará porque el FutureBuilder solo se usa para el loader
          },
        ),
      );
    }

    final q = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.primaryColor,
        elevation: 0,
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
              'communication_ai'.tr(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        )
                      ],
                    ),
                    child: Text(
                      '${'instructions_communication_title'.tr()}\n'
                      '${'instructions_communication_body'.tr()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    key: ValueKey('card_$_currentIndex'),
                    color: const Color(0xFF3E3F4B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TypewriterText(
                            text: q['prompt'],
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: InkWell(
                              onTap: () => _playAudio(q['prompt']),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00A67E),
                                      Color(0xFF00C58C)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.volume_up,
                                        size: 30, color: Colors.white),
                                    const SizedBox(width: 10),
                                    Text(
                                      'button_listen'.tr(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ...List.generate(q['options'].length, (i) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed:
                                      !_answered ? () => _checkAnswer(i) : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF5A5CE0),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 18),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 4,
                                  ),
                                  child: TypewriterText(
                                    text: q['options'][i],
                                    textStyle: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: Image.asset(
                                    'assets/images/logo/qwen_logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Qwen-Lite (1v1)",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDotsIndicator(_questions.length),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
