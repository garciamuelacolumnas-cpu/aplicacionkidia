import 'package:flutter/material.dart';
import 'dart:async';

/// Un widget que muestra texto "tecleándose" (efecto typewriter)
/// y lo centra horizontalmente dentro de su contenedor.
class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? textStyle;
  final Duration charInterval;
  final TextAlign textAlign;

  const TypewriterText({
    Key? key,
    required this.text,
    this.textStyle,
    this.charInterval = const Duration(milliseconds: 30),
    this.textAlign = TextAlign.center,
  }) : super(key: key);

  @override
  _CenteredTypewriterTextState createState() => _CenteredTypewriterTextState();
}

class _CenteredTypewriterTextState extends State<TypewriterText> {
  String _visible = "";
  late Timer _timer;
  int _pos = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.charInterval, (t) {
      if (_pos < widget.text.length) {
        setState(() => _visible += widget.text[_pos++]);
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, // ocupa TODO el ancho
      child: Text(
        _visible,
        style: widget.textStyle,
        textAlign: widget.textAlign, // centrado horizontal
      ),
    );
  }
}
