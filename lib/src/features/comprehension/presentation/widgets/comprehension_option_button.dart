import 'package:flutter/material.dart';

class ComprehensionOptionButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool enabled;
  const ComprehensionOptionButton({
    required this.text,
    required this.onTap,
    this.enabled = true,
  });
  @override
  Widget build(BuildContext c) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        child: Text(text),
      ),
    );
  }
}
