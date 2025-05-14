import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class ConfettiDemoPage extends StatefulWidget {
  const ConfettiDemoPage({Key? key}) : super(key: key);

  @override
  _ConfettiDemoPageState createState() => _ConfettiDemoPageState();
}

class _ConfettiDemoPageState extends State<ConfettiDemoPage> {
  late ConfettiController _controllerCenter;

  @override
  void initState() {
    super.initState();
    _controllerCenter =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _controllerCenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo de Confetti'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Stack(
        children: [
          // Fondo oscuro para resaltar la animación
          Container(
            color: Colors.black,
          ),
          // Botón en el centro para activar confetti
          Center(
            child: ElevatedButton(
              onPressed: () {
                _controllerCenter.play();
              },
              child: const Text('¡Lanzar Confetti!'),
            ),
          ),
          // Confetti en el centro
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: _controllerCenter,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.purple,
                Colors.orange,
                Colors.red,
              ],
              gravity: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
