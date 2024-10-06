// lib/src/features/home/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:kidia/src/features/home/presentation/widgets/category_button.dart';
import '../../../../core/constants/palette.dart';
import '../../../counter/presentation/pages/counter_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.primaryColor,
        leading: IconButton(
          icon: const Icon(
            Icons.menu,
            size: 40,
          ),
          onPressed: () {},
        ),
        actions: [Image.asset('assets/images/kidia_logo.png')],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'BIENVENIDO ÁNGEL',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              '¡Vamos a practicar!',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            CategoryButton(
              imagePath: 'assets/images/academic_logo.png',
              text: 'Académica',
              onPressed: () {
                // Navegar a la página correspondiente
              },
            ),
            const SizedBox(height: 10),
            CategoryButton(
              imagePath: 'assets/images/emotion_logo.png',
              text: 'Emociones',
              onPressed: () {
                // Navegar a la página correspondiente
              },
            ),
            const SizedBox(height: 10),
            CategoryButton(
              imagePath: 'assets/images/languaje_logo.png',
              text: 'Lenguaje',
              onPressed: () {
                // Navegar a la página correspondiente
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navegar a la página del contador
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CounterPage(title: 'Contador'),
                  ),
                );
              },
              child: const Text('Ir al contador'),
            ),
          ],
        ),
      ),
    );
  }
}
