import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:url_launcher/url_launcher.dart';

class AppInfoPage extends StatelessWidget {
  const AppInfoPage({super.key});

  Future<void> _launchTermsUrl() async {
    final Uri url = Uri.parse(
        'https://kidia.app/politicas/'); // <-- tu link aquí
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
                Text(
                  "app_description".tr(),
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                TextButton.icon(
                  onPressed: _launchTermsUrl,
                  icon: const Icon(Icons.policy_outlined),
                  label: Text(
                    "terms_and_conditions".tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                      color: Palette.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Datos Técnicos
                _buildSectionTitle("technical_data".tr()),
                const SizedBox(height: 16),
                _buildInfoCard("version".tr(), "2.0.0"),
                _buildInfoCard("min_sdk".tr(), "Android 21 / iOS 10"),
                _buildInfoCard("last_update".tr(), "may_2025".tr()),
                _buildInfoCard(
                    "developer_email".tr(), "garciamuela2016@gmail.com"),
                const SizedBox(height: 32),
                // Datos del Desarrollador
                _buildSectionTitle("developer_data".tr()),
                const SizedBox(height: 16),
                _buildInfoCard(
                    "developer_name".tr(), "Luis Jerónimo Loera Moreno"),
                _buildInfoCard(
                    "developer_email".tr(), "jeronimoloerac@gmail.com"),
                _buildInfoCard("developer_phone".tr(), "+52 8331592116"),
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
