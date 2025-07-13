import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AnimatedAILoader extends StatefulWidget {
  final String imagePath;
  const AnimatedAILoader({super.key, required this.imagePath});

  @override
  _AnimatedAILoaderState createState() => _AnimatedAILoaderState();
}

class _AnimatedAILoaderState extends State<AnimatedAILoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )
      ..addListener(() {
        if (mounted) setState(() {});
      })
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _ctrl.value;
    final rotation = progress * 2 * pi;
    final opacity = 0.3 + (0.7 * progress);
    final isSquare = progress >= 0.5;

    final pulseFactor = 1.0 + 0.5 * (1 - (progress - 0.5).abs() * 2);
    final baseOuterSize = 100.0;
    final outerSize = baseOuterSize * pulseFactor;
    final outerOpacity = 0.2 + 0.3 * (1 - (progress - 0.5).abs() * 2);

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
                      color: Theme.of(context).primaryColor.withOpacity(0.4),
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
                      shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
                      border: Border.all(
                        width: 6,
                        color: Theme.of(context).primaryColor.withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
              ),
              Image.asset(
                widget.imagePath,
                width: 60,
                height: 60,
                errorBuilder: (ctx, err, st) =>
                    const Icon(Icons.smart_toy, size: 60, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'creating_with_ai'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          // Puntos animados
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
                  color: Theme.of(context).primaryColor.withOpacity(dotOpacity),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
