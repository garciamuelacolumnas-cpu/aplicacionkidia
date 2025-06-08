import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';

class AreasOfOpportunityPage extends StatelessWidget {
  const AreasOfOpportunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Áreas de Oportunidad"),
        centerTitle: true,
        backgroundColor: Palette.primaryColor,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffE3F2FD), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildAreaCard(
              title: "Educacional",
              imagePath: "assets/images/academic_logo.png",
              description:
                  "En KID-IA, el área educacional está diseñada para que los usuarios desarrollen habilidades fundamentales en el ámbito académico. En colaboración con el tutor, las actividades se adaptan a las necesidades individuales del usuario. Por ejemplo, se pueden desarrollar habilidades como:\n\n• Escritura de vocales y palabras\n• Trazado de números\n• Mejora de la redacción y comprensión lectora\n\nEsto permitirá a los usuarios avanzar a su propio ritmo y desarrollar una base sólida para futuros aprendizajes.",
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Lenguaje",
              imagePath: "assets/images/languaje_logo.png",
              description:
                  "En KID-IA, el área de lenguaje está diseñada para que los usuarios desarrollen habilidades fundamentales en el ámbito del lenguaje. En colaboración con el tutor, las actividades se adaptan a las necesidades individuales del usuario. Por ejemplo, se pueden comenzar con trabajos de:\n\n• Pronunciación de vocales, palabras y números\n• Reconocimiento y uso de palabras cotidianas relacionadas con su ambiente\n• Desarrollo de habilidades lingüísticas básicas para mejorar la comunicación efectiva\n\nDe esta manera, los usuarios podrán consolidar su dominio del lenguaje y alcanzar una mayor confianza en su capacidad de expresión.",
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Autonomía",
              imagePath: "assets/images/autonomy_logo.png",
              description:
                  "En KID-IA, el área de autonomía está diseñada para fomentar la independencia y autonomía del usuario en su vida diaria. Dentro de este apartado, se desarrollarán actividades ocupacionales mediante la siguiente estrategia:\n\n• El usuario toma una fotografía del ambiente que lo rodea.\n• La app analiza la imagen y recomienda actividades personalizadas.\n• El objetivo es que el usuario desarrolle habilidades para realizar tareas de forma autónoma, sin depender de un tutor.\n\nEsto aumentará la confianza del usuario y su capacidad para tomar decisiones independientes.",
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Emociones",
              imagePath: "assets/images/emotion_logo.png",
              description:
                  "En KID-IA, el área de Emociones ayuda al niño a identificar y gestionar sus sentimientos. A través de imágenes y situaciones cotidianas, se proponen actividades para:\n\n• Nombrar emociones básicas (feliz, triste, enojado, sorprendido).\n• Reconocer expresiones faciales y tonos de voz.\n• Practicar respuestas adecuadas a cada emoción.\n\nDe este modo, el niño gana seguridad para expresar lo que siente y entender cómo se sienten los demás.",
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Comprensión",
              imagePath: "assets/images/comprehension_logo.png",
              description:
                  "En KID-IA, el área de Comprensión trabaja la capacidad de entender y procesar información visual y verbal. Mediante imágenes y preguntas sencillas, se enseñan:\n\n• Atención al detalle (colores, objetos, acciones).\n• Relación de lo que ve con preguntas concretas.\n• Vocabulario descriptivo básico.\n\nAsí, el niño mejora su habilidad para fijarse en detalles y responder correctamente a lo que observa.",
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Comunicación",
              imagePath: "assets/images/comunication_logo.jpg",
              description:
                  "En KID-IA, el área de Comunicación refuerza la forma amable y efectiva de pedir y responder en situaciones cotidianas. Con diálogos interactivos, propone:\n\n• Frases cortas para solicitar objetos o ayuda (“¿Me das…?”).\n• Elección de la opción más educada según el contexto.\n• Práctica de turnos de habla y modulación de voz.\n\nEl objetivo es que el niño aprenda a expresarse con cortesía y claridad en su día a día.",
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaCard({
    required String title,
    required String imagePath,
    required String description,
  }) {
    return Card(
      elevation: 8,
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            // Imagen representativa (cuadrada y centrada)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 150,
                  height: 150,
                  color: Colors.grey[300],
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Descripción
            Text(
              description,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}
