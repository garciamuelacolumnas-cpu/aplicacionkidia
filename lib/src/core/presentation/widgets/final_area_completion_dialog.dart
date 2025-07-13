import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FinalAreaCompletionDialog extends StatefulWidget {
  final VoidCallback onContinue;
  const FinalAreaCompletionDialog({Key? key, required this.onContinue})
      : super(key: key);

  @override
  State<FinalAreaCompletionDialog> createState() =>
      _FinalAreaCompletionDialogState();
}

class _FinalAreaCompletionDialogState extends State<FinalAreaCompletionDialog> {
  late final ConfettiController _confettiController;
  final AudioPlayer _player = AudioPlayer();

  bool _soundEnabled = true;
  int _soundFinalChoice = 0;

  static const _kEnabledKey = 'soundEnabled';
  static const _kFinalKey = 'soundFinalChoice';

  static const _finalSounds = [
    'sounds/success1.mp3',
    'sounds/success2.mp3',
    'sounds/success3.mp3',
    'sounds/success4.mp3',
  ];

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();

    _loadPrefsAndPlay();
  }

  Future<void> _loadPrefsAndPlay() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(_kEnabledKey) ?? true;
    _soundFinalChoice = prefs.getInt(_kFinalKey) ?? 0;

    if (_soundEnabled) {
      final path = _finalSounds[_soundFinalChoice];
      try {
        await _player.play(AssetSource(path));
      } catch (e, st) {
        debugPrint('Error al reproducir $path → $e\n$st');
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _player.dispose();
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
                Text(
                  "area_completed_title".tr(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "${"area_completed_message".tr()} 🎉",
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onContinue();
                  },
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: Text("back_to_home_button".tr()),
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
