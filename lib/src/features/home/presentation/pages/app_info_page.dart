import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:url_launcher/url_launcher.dart';

class AppInfoPage extends StatelessWidget {
  const AppInfoPage({super.key});

  Future<void> _launchTermsUrl() async {
    final Uri url = Uri.parse(
        'https://elcalvin14.github.io/politics.kidia.github.io/'); // <-- tu link aquí
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Información de la App"),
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo en una tarjeta con fondo y esquinas redondeadas
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Palette.primaryColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Image.asset(
                      'assets/images/logo/kidia_logo2.png',
                      width: 150,
                      height: 150,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "KID IA",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  "KID IA es una aplicación didáctica para pacientes con TEA. La app ofrece actividades interactivas que ayudan a mejorar la comunicación, autonomía y otras habilidades, utilizando tecnología de IA y reconocimiento de voz y trazos.",
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                TextButton.icon(
                  onPressed: _launchTermsUrl,
                  icon: const Icon(Icons.policy_outlined),
                  label: const Text(
                    "Términos y condiciones de servicio",
                    style: TextStyle(
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                      color: Palette.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Datos Técnicos
                _buildSectionTitle("Datos Técnicos"),
                const SizedBox(height: 16),
                _buildInfoCard("Versión", "1.0.5"),
                _buildInfoCard("SDK Mínimo", "Android 21 / iOS 10"),
                _buildInfoCard("Última Actualización", "Abril 2025"),
                const SizedBox(height: 32),
                // Datos del Desarrollador
                _buildSectionTitle("Datos del Desarrollador"),
                const SizedBox(height: 16),
                _buildInfoCard("Nombre", "Luis Jerónimo Loera Moreno"),
                _buildInfoCard("Correo", "jeronimoloerac@gmail.com"),
                _buildInfoCard("Teléfono", "+52 8331592116"),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(value),
      ),
    );
  }
}
