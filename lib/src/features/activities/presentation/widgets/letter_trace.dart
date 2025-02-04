import 'dart:ui';
import 'package:flutter/material.dart';

class LetterTraceWidget extends StatefulWidget {
  final String letter;

  const LetterTraceWidget({Key? key, required this.letter}) : super(key: key);

  @override
  _LetterTraceWidgetState createState() => _LetterTraceWidgetState();
}

class _LetterTraceWidgetState extends State<LetterTraceWidget> {
  List<Offset> _connectedPoints = [];
  late List<Offset> _guidePoints;
  Offset? _currentPoint;

  @override
  void initState() {
    super.initState();
    _guidePoints = _generateGuidePoints(widget.letter);
  }

  List<Offset> _generateGuidePoints(String letter) {
    if (letter == "A") {
      return [
        Offset(200, 160), // Superior
        Offset(140, 300), // Izquierda
        Offset(260, 300), // Derecha
        Offset(100, 400), // Base izquierda
        Offset(300, 400), // Base derecha
      ];
    } else if (letter == "a") {
      return [
        Offset(200, 150), // Inicio círculo
        Offset(250, 200), // Derecha
        Offset(200, 250), // Abajo círculo
        Offset(150, 200), // Izquierda
        Offset(250, 150), // Palito superior
        Offset(250, 300), // Palito inferior
      ];
    }
    return [];
  }

  void _handlePanStart(DragStartDetails details) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Offset localPosition = renderBox.globalToLocal(details.globalPosition);

    for (var point in _guidePoints) {
      if ((localPosition - point).distance < 20) {
        _currentPoint = point;
        break;
      }
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_currentPoint == null) return;

    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Offset localPosition = renderBox.globalToLocal(details.globalPosition);

    for (var point in _guidePoints) {
      if ((localPosition - point).distance < 20 && point != _currentPoint) {
        setState(() {
          if (!_connectedPoints.contains(_currentPoint!)) {
            _connectedPoints.add(_currentPoint!);
          }
          _connectedPoints.add(point);
        });
        _currentPoint = point;
        break;
      }
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    _currentPoint = null;
  }

  void _handleClear() {
    setState(() {
      _connectedPoints.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanStart: _handlePanStart,
              onPanUpdate: _handlePanUpdate,
              onPanEnd: _handlePanEnd,
              child: CustomPaint(
                painter: LetterPainter(
                  guidePoints: _guidePoints,
                  connectedPoints: _connectedPoints,
                  letter: widget.letter,
                ),
                size: Size(double.infinity, double.infinity),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon:
                      Icon(Icons.arrow_back_ios, size: 32, color: Colors.blue),
                  onPressed: () {},
                ),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding:
                            EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleClear,
                      child: Text(
                        "Limpiar",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding:
                            EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {},
                      child: Text(
                        "Siguiente",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.arrow_forward_ios,
                      size: 32, color: Colors.blue),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LetterPainter extends CustomPainter {
  final List<Offset> guidePoints;
  final List<Offset> connectedPoints;
  final String letter;

  LetterPainter({
    required this.guidePoints,
    required this.connectedPoints,
    required this.letter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final letterPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 50.0
      ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.fill;

    final connectionPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 24.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Path letterPath = Path();

    if (letter == "A") {
      letterPath.moveTo(100, 400);
      letterPath.lineTo(185, 180);
      letterPath.quadraticBezierTo(200, 150, 215, 180);
      letterPath.lineTo(300, 400);

      letterPath.moveTo(150, 300);
      letterPath.lineTo(250, 300);
    }

    canvas.drawPath(letterPath, letterPaint);

    for (var point in guidePoints) {
      canvas.drawCircle(point, 20, pointPaint);
    }

    for (int i = 0; i < connectedPoints.length - 1; i++) {
      canvas.drawLine(
        connectedPoints[i],
        connectedPoints[i + 1],
        connectionPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
