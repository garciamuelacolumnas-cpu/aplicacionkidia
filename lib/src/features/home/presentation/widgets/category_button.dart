// lib/src/features/home/presentation/widgets/category_button.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/palette.dart';

class CategoryButton extends StatelessWidget {
  final String imagePath;
  final String text;
  final VoidCallback onPressed;

  const CategoryButton({
    Key? key,
    required this.imagePath,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String _text(String category) {
      switch (category) {
        case 'Educacional':
          return 'area_educational'.tr();
        case 'Autonomía':
          return 'area_autonomy'.tr();
        case 'Emociones':
          return 'area_emotions'.tr();
        case 'Lenguaje':
          return 'area_language'.tr();
        case 'Sensorial':
          return 'area_sensory'.tr();
        case 'Conducta':
          return 'area_conduct'.tr();
        case 'Comprensión':
          return 'area_comprehension'.tr();
        case 'Comunicación':
          return 'area_communication'.tr();
        default:
          return ' ';
      }
    }

    return Stack(
      children: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(220, 60),
            backgroundColor: Palette.secondaryColor,
            side: const BorderSide(color: Palette.primaryColor, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                imagePath,
                width: 50,
                height: 50,
              ),
              const SizedBox(width: 10),
              Text(
                _text(text),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: Colors.black),
              ),
            ],
          ),
        ),
        if (text == "Lenguaje" ||
            text == "Autonomía" ||
            text == "Emociones" ||
            text == "Comunicación")
          Positioned(
            top: 0,
            right: 0,
            child: _AICircularBadge(
              gradient: [
                Color(0xFF00A67E),
                Color(0xFF00C58C),
              ],
            ),
          ),
        if (text == "Emociones" || text == "Comprensión")
          Positioned(
            top: 0,
            right: 0,
            child: _AICircularBadge(
              gradient: const [
                Color(0xFF5B45F2), // púrpura oscuro
                Color(0xFF8E6EF2), // violeta intermedio
                Color(0xFFB287FC), // lila claro
              ],
            ),
          ),
        if (text == 'Educacional')
          Positioned(
            top: 0,
            right: 0,
            child: _AICircularBadge(
              gradient: [
                Color(0xFF4285F4),
                Color(0xFF3367D6),
              ],
            ),
          )
      ],
    );
  }
}

class _AICircularBadge extends StatelessWidget {
  final List<Color> gradient;

  const _AICircularBadge({Key? key, required this.gradient}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'IA',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
