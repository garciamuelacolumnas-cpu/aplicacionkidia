// lib/src/features/communication/presentation/pages/communication_page.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/animated_ai_loader.dart';
import 'package:kidia/src/core/services/tts_service.dart';
import 'package:kidia/src/features/communication/data/services/ai_communication_service.dart';
import 'package:kidia/src/features/communication/domain/usecases/generate_communication_question_use_case.dart';
import 'package:kidia/src/features/communication/domain/repositories/communication_progress_repository.dart';
import 'package:kidia/src/features/communication/presentation/widgets/communication_option_button.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/features/communication/presentation/widgets/typewriter_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/communication_question.dart';
import '../../domain/entities/activity.dart';

class CommunicationPage extends StatefulWidget {
  const CommunicationPage({Key? key}) : super(key: key);

  @override
  _CommunicationPageState createState() => _CommunicationPageState();
}

class _CommunicationPageState extends State<CommunicationPage> {
  late final AICommunicationService _aiService;
  late final GenerateCommunicationQuestionUseCase _generateUseCase;
  final CommunicationProgressRepository _repo =
      sl<CommunicationProgressRepository>();

  late Future<List<CommunicationQuestion>> _futureQuestions;
  List<CommunicationQuestion> _questions = [];
  bool _answered = false;
  int _currentIndex = 0;
  late final TtsService _tts;
  int _remainingAttempts = 3;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    // **Aquí** inicializas tu servicio con la key:
    _aiService = AICommunicationService(
        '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');
    _generateUseCase = GenerateCommunicationQuestionUseCase(_aiService);
    _tts = sl<TtsService>();
    _futureQuestions = _generateUseCase();
    _loadNewQuestion();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _loadNewQuestion() {
    setState(() {
      _answered = false;
      _remainingAttempts = 3;
      _attempts = 0;
    });
  }

  Future<void> _playAudio(String text) async {
    await _tts.speak(text);
  }

  double _calculateScore() {
    if (_attempts == 0) {
      return 100.0;
    }
    if (_attempts == 1) {
      return 66.0;
    } else {
      return 33.0;
    }
  }

  void _checkAnswer(CommunicationQuestion q, int chosen) async {
    final correct = chosen == q.correctIndex;
    final uid = Supabase.instance.client.auth.currentUser!.id;

    // Calcula score según intentos
    final score = correct ? _calculateScore() : 0.0;

    await _repo.addActivity(
      uid,
      Activity(
        area: 'Comunicación',
        score: score,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    if (correct) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => SuccessDialog(
            onContinue: () {
              _onNext();
            },
            success: true),
      );
    } else {
      _attempts++;
      _remainingAttempts--;

      if (_remainingAttempts > 0) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => SuccessDialog(
            onContinue: () {
              setState(() => _answered = false);
            },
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

  void _onNext() {
    if (_currentIndex < 4) {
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
          onContinue: () {
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  Widget _buildDotsIndicator(int total, int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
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

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder<List<CommunicationQuestion>>(
        future: _futureQuestions,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const AnimatedAILoader(
              imagePath: 'assets/images/logo/opeai_logo.png',
            );
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final qd = snap.data!;
          print(qd);
          final q = qd[_currentIndex];

          return Stack(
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
                                offset: Offset(0, 4))
                          ],
                        ),
                        child: Text(
                          '${'instructions_communication_title'.tr()}\n'
                          '${'instructions_communication_body'.tr()}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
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
                                text: q.prompt,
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
                                  onTap: () => _playAudio(q.prompt),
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                              ...List.generate(q.options.length, (i) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: !_answered
                                          ? () => _checkAnswer(q, i)
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                            0xFF5A5CE0), // violeta suave
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 18),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        elevation: 4,
                                      ),
                                      child: TypewriterText(
                                        text: q.options[i],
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
                                        'assets/images/logo/open_ai_logo.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'powered_by_openai'.tr(),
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
                      _buildDotsIndicator(qd.length, _currentIndex),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
