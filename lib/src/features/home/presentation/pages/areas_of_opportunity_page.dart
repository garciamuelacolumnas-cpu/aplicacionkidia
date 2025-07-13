import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';

class AreasOfOpportunityPage extends StatelessWidget {
  const AreasOfOpportunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("page_title".tr()),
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
              title: "Educational.title".tr(),
              imagePath: "assets/images/academic_logo.png",
              description: "Educational.description".tr(),
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Language.title".tr(),
              imagePath: "assets/images/languaje_logo.png",
              description: "Language.description".tr(),
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Autonomy.title".tr(),
              imagePath: "assets/images/autonomy_logo.png",
              description: "Autonomy.description".tr(),
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Emotions.title".tr(),
              imagePath: "assets/images/emotion_logo.png",
              description: "Emotions.description".tr(),
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Comprehension.title".tr(),
              imagePath: "assets/images/comprehension_logo.png",
              description: "Comprehension.description".tr(),
            ),
            const SizedBox(height: 16),
            _buildAreaCard(
              title: "Communication.title".tr(),
              imagePath: "assets/images/comunication_logo.jpg",
              description: "Communication.description".tr(),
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
