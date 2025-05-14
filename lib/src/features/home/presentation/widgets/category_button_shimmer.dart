import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';

class CategoryButtonPlaceholder extends StatelessWidget {
  const CategoryButtonPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    // Mismas medidas y borderRadius que tu CategoryButton
    return Container(
      width: 220,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.primaryColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Círculo para el icono
          Container(
            width: 50,
            height: 50,
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          // Línea de texto simulada
          Container(
            width: 100,
            height: 20,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
