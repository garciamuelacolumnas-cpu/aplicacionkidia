import 'package:flutter/material.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/core/presentation/widgets/final_area_completion_dialog.dart';
import 'package:kidia/src/core/presentation/widgets/succes_dialog.dart';
import 'package:kidia/src/features/comprehension/data/services/ai_comprehension_service.dart';
import 'package:kidia/src/features/comprehension/domain/entities/comprehension_question.dart';
import 'package:kidia/src/features/comprehension/presentation/widgets/typewriter_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/activity.dart';
import '../../domain/repositories/user_progress_repository.dart';
import '../../domain/usecases/generate_emotion_question_use_case.dart';
import '../widgets/comprehension_option_button.dart';

class ComprehensionPage extends StatefulWidget {
  const ComprehensionPage({super.key});
  @override
  _ComprehensionPageState createState() => _ComprehensionPageState();
}

class _ComprehensionPageState extends State<ComprehensionPage> {
  final _aiService = AIComprehensionService(
    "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",
  );
  late final GenerateEmotionQuestionUseCase _generate;
  final ComprehensionProgressRepository _repo =
      sl<ComprehensionProgressRepository>();

  late Future<ComprehensionQuestion> _futureQuestion;
  bool _answered = false;
  int _current = 0;
  int _remainingAttempts = 3;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _generate = GenerateEmotionQuestionUseCase(_aiService);
    _loadNewQuestion();
  }

  void _loadNewQuestion() {
    setState(() {
      _futureQuestion = _generate();
      _answered = false;
      _remainingAttempts = 3;
      _attempts = 0;
    });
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

  void _checkAnswer(ComprehensionQuestion q, int chosen) async {
    final correct = chosen == q.correctIndex;
    final uid = Supabase.instance.client.auth.currentUser!.id;

    // Calcula score según intentos
    final score = correct ? _calculateScore() : 0.0;

    await _repo.addActivity(
      uid,
      Activity(
        area: 'Comprensión',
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
    Navigator.pop(context);
    // Quiz de 5 preguntas
    if (_answered && _current < 4) {
      _current++;
      _loadNewQuestion();
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => FinalAreaCompletionDialog(
          onContinue: () {
            Navigator.pop(context);
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.secondaryColor,
      appBar: AppBar(
        backgroundColor: Palette.primaryColor,
        elevation: 0,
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
              'Comprensión IA',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<ComprehensionQuestion>(
        future: _futureQuestion,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Creando tu actividad…', style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Text(
                'Error: ${snap.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          final q = snap.data!;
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
              SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    // — Instrucciones
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        children: const [
                          Text(
                            'INSTRUCCIONES',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '1. Observa atentamente la imagen.\n'
                            '2. Lee la pregunta que aparece abajo.\n'
                            '3. Selecciona la opción que mejor describe lo que sucede.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Card(
                      color: const Color(0xFF434454),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TypewriterText(
                              text: q.prompt,
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                q.imageUrl,
                                height: 250,
                                width: 250,
                                fit: BoxFit.fill,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ...List.generate(q.options.length, (i) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: ElevatedButton(
                                  onPressed: !_answered
                                      ? () => _checkAnswer(q, i)
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00A67E),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 18),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 4,
                                  ),
                                  child: Text(
                                    q.options[i],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: Image.asset(
                                        "assets/images/logo/opeai_logo.png",
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Creada por OpenAI",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF7F00FF),
                                        Color(0xFFE100FF),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: const [
                                      Icon(Icons.auto_awesome,
                                          size: 14, color: Colors.white),
                                      SizedBox(width: 6),
                                      Text(
                                        'Potenciado por DALL·E',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
