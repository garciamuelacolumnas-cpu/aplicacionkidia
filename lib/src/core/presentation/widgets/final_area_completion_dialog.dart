import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class FinalAreaCompletionDialog extends StatefulWidget {
  final VoidCallback onContinue;

  const FinalAreaCompletionDialog({
    super.key,
    required this.onContinue,
  });

  @override
  State<FinalAreaCompletionDialog> createState() =>
      _FinalAreaCompletionDialogState();
}

class _FinalAreaCompletionDialogState extends State<FinalAreaCompletionDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            gravity: 0.3,
            numberOfParticles: 50,
            colors: const [
              Colors.blue,
              Colors.green,
              Colors.pink,
              Colors.amber,
              Colors.purple,
            ],
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded,
                    size: 80, color: Colors.amber),
                const SizedBox(height: 12),
                const Text(
                  "¡Área completada!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  "¡Has terminado todas las actividades de esta área!\nEstamos muy orgullosos de ti 🎉",
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onContinue();
                  },
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: const Text("Volver al inicio"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
