import 'package:kidia/src/features/home/presentation/pages/patientDetailsPage.dart';
import 'package:kidia/src/features/home/presentation/pages/qr_scanner_page.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kidia/src/features/auth/presentation/pages/login_page.dart';

class SpecialistHomePage extends StatelessWidget {
  const SpecialistHomePage({super.key});

  void _showAppInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal[700],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Image.asset(
                  'assets/images/logo/kidia_logo2.png',
                  height: 80,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "KID-IA para Especialistas",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                "Versión: 1.0.0",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "Una plataforma avanzada de IA para apoyar la evaluación y seguimiento de pacientes con TEA.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const SplashScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(
                Icons.exit_to_app,
                size: 20,
                color: Palette.secondaryColor,
              ),
              label: const Text(
                "Cerrar Sesión",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Cerrar",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Especialista",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal[700],
        leading: Builder(builder: (context) {
          return IconButton(
            icon: const Icon(Icons.menu, size: 32), // Menú más sutil
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          );
        }),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, size: 28),
            onPressed: () => _showAppInfoDialog(context),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.teal[700],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo/kidia_logo2.png',
                    width: 130,
                    height: 130,
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context);
                // Aquí iría la navegación a la página de perfil
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configuraciones'),
              onTap: () {
                Navigator.pop(context);
                // Aquí iría la navegación a configuración
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage(
                      'assets/images/profile/specialist_default.jpeg'),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.edit, size: 24, color: Colors.teal),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              "Mtra. Teódula Del Ángel Arteaga",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Licenciada en Psicología",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Divider(height: 30, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.schedule, color: Colors.teal, size: 20),
                SizedBox(width: 5),
                Text(
                  "Disponible: Lunes a Viernes 9 AM - 4 PM",
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildPatientCard(
                    context,
                    "Rodrigo Hernández",
                    "Autismo Grado 2",
                    'assets/images/profile/avatar_default.jpg',
                    "12/06/2016",
                    "María López",
                    "04/02/2025",
                    [
                      {
                        "area": "Autonomía",
                        "score": 100.0,
                        "date": "2025-02-04 20:15:30"
                      },
                      {
                        "area": "Lenguaje",
                        "score": 66.0,
                        "date": "2025-02-04 20:13:35"
                      },
                    ],
                  ),
                  _buildPatientCard(
                    context,
                    "Isaac Soto",
                    "Autismo Grado 2",
                    'assets/images/profile/avatar_default.jpg',
                    "15/09/2017",
                    "Carlos Méndez",
                    "04/02/2025",
                    [
                      {
                        "area": "Autonomía",
                        "score": 100.0,
                        "date": "2025-02-05 03:50:43"
                      },
                      {
                        "area": "Educacional",
                        "score": 33.0,
                        "date": "2025-02-05 03:53:53"
                      },
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QRScannerPage()),
          );
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.qr_code_scanner, color: Colors.white),
      ),
    );
  }

  Widget _buildPatientCard(
      BuildContext context,
      String name,
      String condition,
      String urlImage,
      String birthDate,
      String tutorName,
      String accountCreated,
      List<Map<String, dynamic>> progressData) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Margen degradado alrededor de la tarjeta
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A67E), Color(0xFF00C58C)], // Verde moderno
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white, // Fondo blanco dentro del margen degradado
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                leading: CircleAvatar(
                  backgroundImage: AssetImage(urlImage),
                  radius: 28,
                ),
                title: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Row(
                  children: [
                    const Icon(Icons.local_hospital,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(
                      "Condición: $condition",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal[50],
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                    color: Colors.teal,
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PatientDetailsPage(
                        name: name,
                        birthDate: birthDate,
                        tutorName: tutorName,
                        accountCreated: accountCreated,
                        progressData: progressData,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
