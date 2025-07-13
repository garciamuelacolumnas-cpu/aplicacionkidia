import 'package:easy_localization/easy_localization.dart';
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
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actionsAlignment: MainAxisAlignment.center,
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Image.asset(
                  'assets/images/logo/kidia_logo2.png',
                  height: 80,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Specialist',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Divider(color: Colors.grey),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Version: 1.0.0',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'An advanced AI platform to support the assessment and monitoring of ASD patients.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: 32),
            ],
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 4,
              ),
              icon: const Icon(
                Icons.exit_to_app,
                size: 20,
                color: Colors.white,
              ),
              label: const Text(
                'Log Out',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Close',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
          "specialist".tr(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFF2E7D32),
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
                color: Color(0xFF2E7D32),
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
              title: Text('home'.tr()),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text('settings'.tr()),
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
            Card(
              elevation: 5,
              shadowColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: const AssetImage(
                              'assets/images/profile/specialist_default.jpeg'),
                        ),
                        // Botón editar
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {/* editar perfil */},
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.edit,
                                size: 20,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Mtra. Teódula Del Ángel Arteaga",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Licensed Psychologist",
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey[300], thickness: 1),
                    const SizedBox(height: 16),
                    // Etiqueta de disponibilidad
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.schedule,
                              size: 18, color: Color(0xFF2E7D32)),
                          SizedBox(width: 6),
                          Text(
                            "Available: Monday to Friday 9 AM - 4 PM",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  _buildPatientCard(
                    context,
                    "Rodrigo Hernández",
                    "Autism Level 2",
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
                    "Autism Level 2",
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
        backgroundColor: Color(0xFF2E7D32),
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
    List<Map<String, dynamic>> progressData,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          // Degradado ligero alrededor del Card
          gradient: LinearGradient(
            colors: [Color(0xFF2E7D32).withOpacity(0.3), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(2),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PatientDetailsPage(
                    name: name,
                    birthDate: birthDate,
                    tutorName: tutorName,
                    accountCreated: accountCreated,
                    progressData: progressData,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                children: [
                  // Avatar + edit icon overlay
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage: AssetImage(urlImage),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: Icon(
                            Icons.edit,
                            color: Color(0xFF2E7D32),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 16),

                  // Datos principales
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Condición como chip
                        Chip(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: Colors.grey.shade100,
                          label: Text(
                            condition,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          avatar: const Icon(
                            Icons.local_hospital,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Fechas y tutor en dos filas
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _InfoLabel(
                              icon: Icons.cake,
                              text: birthDate,
                            ),
                            _InfoLabel(
                              icon: Icons.people,
                              text: tutorName,
                            ),
                            _InfoLabel(
                              icon: Icons.calendar_today,
                              text: accountCreated,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Flecha de navegación
                  const Icon(
                    Icons.chevron_right,
                    size: 28,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }
}
