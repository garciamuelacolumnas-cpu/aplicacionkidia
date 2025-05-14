import 'package:flutter/material.dart';

class CommunicationOptionButton extends StatelessWidget {
  final String text;
  final bool enabled;
  final VoidCallback onTap;

  const CommunicationOptionButton({
    Key? key,
    required this.text,
    required this.enabled,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext c) {
    return ElevatedButton(
      onPressed: enabled ? onTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? Color(0xFF00A67E) : Colors.grey,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child:
          Text(text, style: const TextStyle(fontSize: 18, color: Colors.white)),
    );
  }
}
