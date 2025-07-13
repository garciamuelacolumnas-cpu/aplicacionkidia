import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SuccessDialog extends StatefulWidget {
  final VoidCallback onContinue;
  final bool success;

  const SuccessDialog({
    Key? key,
    required this.onContinue,
    required this.success,
  }) : super(key: key);

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> {
  late final ConfettiController _confettiController;
  final AudioPlayer _player = AudioPlayer();

  // Flags de sonido
  bool _soundEnabled = true;
  int _soundSuccessChoice = 0;

  static const _kEnabledKey = 'soundEnabled';
  static const _kSuccessKey = 'soundSuccessChoice';

  // Ya inicializadas *sincrónicamente* en initState:
  late final String _message;
  late final String _emoji;
  late final Color _bgColor;

  static const _successSounds = [
    'sounds/success1.mp3',
    'sounds/success2.mp3',
    'sounds/success3.mp3',
    'sounds/success4.mp3',
    'sounds/writing1.mp3',
  ];

  final List<String> _successMessages = [
    'success_message_1'.tr(), // ¡Eso! ¡Sigue así!
    'success_message_2'.tr(), // ¡Excelente trabajo!
    'success_message_3'.tr(), // ¡Eres increíble!
    'success_message_4'.tr(), // ¡Muy bien hecho!
    'success_message_5'.tr(), // ¡Súper! ¡Lo lograste!
    'success_message_6'.tr(), // ¡Gran esfuerzo!
    'success_message_7'.tr(), // ¡Eres una estrella!
    'success_message_8'.tr(), // ¡Qué bonito trabajo!
    'success_message_9'.tr(), // ¡Tu constancia es maravillosa!
    'success_message_10'.tr(), // ¡Wow! ¡Qué gran avance!
  ];

  final List<String> _failMessages = [
    'fail_message_1'.tr(), // ¡No te rindas! 💪
    'fail_message_2'.tr(), // ¡Tú puedes lograrlo!
    'fail_message_3'.tr(), // ¡Sigue intentando!
    'fail_message_4'.tr(), // ¡Vas muy bien!
    'fail_message_5'.tr(), // ¡Casi lo logras!
    'fail_message_6'.tr(), // ¡Buen intento!
    'fail_message_7'.tr(), // ¡Practicar te hace mejor!
    'fail_message_8'.tr(), // ¡Lo harás mejor la próxima vez!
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
    // 1) Confetti sincrónico
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    if (widget.success) {
      _confettiController.play();
    }

    // 2) Mensaje, emoji y color sincrónico
    final rand = Random();
    if (widget.success) {
      _message = _successMessages[rand.nextInt(_successMessages.length)];
      _emoji = _emojisSuccess[rand.nextInt(_emojisSuccess.length)];
    } else {
      _message = _failMessages[rand.nextInt(_failMessages.length)];
      _emoji = _emojisFail[rand.nextInt(_emojisFail.length)];
    }
    _bgColor = _bgColors[rand.nextInt(_bgColors.length)];

    // 3) Carga async de prefs y sonido
    _loadPrefsAndPlay();
  }

  Future<void> _loadPrefsAndPlay() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(_kEnabledKey) ?? true;
    _soundSuccessChoice = prefs.getInt(_kSuccessKey) ?? 2;

    if (_soundEnabled && widget.success) {
      final path = _successSounds[_soundSuccessChoice];
      try {
        await _player.play(AssetSource(path));
      } catch (e, st) {
        debugPrint('Error al reproducir $path → $e\n$st');
      }
    }
    // refresca por si cambian cosas en la UI
    setState(() {});
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.success ? "success_title".tr() : "try_again_title".tr();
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
            width: 320,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4)),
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
                      fontFamily: "ComicNeue"),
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
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    "next".tr(),
                    style: const TextStyle(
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
