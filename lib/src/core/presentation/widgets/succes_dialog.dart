import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class SuccessDialog extends StatefulWidget {
  final VoidCallback onContinue;
  final bool success;

  const SuccessDialog({
    super.key,
    required this.onContinue,
    required this.success,
  });

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> {
  late ConfettiController _confettiController;
  late String _message;
  late String _emoji;
  late Color _bgColor;

  final List<String> _successMessages = [
    "¡Eso! ¡Sigue así!",
    "¡Excelente trabajo!",
    "¡Eres increíble!",
    "¡Muy bien hecho!",
    "¡Súper! ¡Lo lograste!",
    "¡Gran esfuerzo!",
    "¡Eres una estrella!",
    "¡Qué bonito trabajo!",
    "¡Tu constancia es maravillosa!",
    "¡Wow! ¡Qué gran avance!",
  ];

  final List<String> _failMessages = [
    "¡No te rindas! 💪",
    "¡Tú puedes lograrlo!",
    "¡Sigue intentando!",
    "¡Vas muy bien!",
    "¡Casi lo logras!",
    "¡Buen intento!",
    "¡Practicar te hace mejor!",
    "¡Lo harás mejor la próxima vez!",
  ];

  final List<String> _emojisSuccess = ["🏆", "🏅", "💪", "🌟", "🎉"];
  final List<String> _emojisFail = ["💪", "🔄", "👊", "✨", "🤗"];

  final List<Color> _bgColors = [
    Color(0xFFFFF8E1),
    Color(0xFFE1F5FE),
    Color(0xFFF3E5F5),
    Color(0xFFF1F8E9),
    Color(0xFFFFEBEE),
    Color(0xFFFFF3E0),
  ];

  @override
  void initState() {
    super.initState();
    final rand = Random();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    if (widget.success) _confettiController.play();

    _message = widget.success
        ? _successMessages[rand.nextInt(_successMessages.length)]
        : _failMessages[rand.nextInt(_failMessages.length)];

    _emoji = widget.success
        ? _emojisSuccess[rand.nextInt(_emojisSuccess.length)]
        : _emojisFail[rand.nextInt(_emojisFail.length)];

    _bgColor = _bgColors[rand.nextInt(_bgColors.length)];
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.success ? "¡Bien hecho!" : "¡Sigue intentando!";
    final titleColor =
        widget.success ? Colors.green.shade800 : Colors.deepOrange;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.success)
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              gravity: 0.3,
              numberOfParticles: 35,
              colors: const [
                Colors.pinkAccent,
                Colors.blueAccent,
                Colors.orange,
                Colors.green,
                Colors.purple,
              ],
            ),
          Container(
            width: 320, // Ancho fijo
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_emoji, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: "Fredoka",
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    fontFamily: "ComicNeue",
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onContinue();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        widget.success ? Colors.green : Colors.deepOrange,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Continuar",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: "Nunito"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
