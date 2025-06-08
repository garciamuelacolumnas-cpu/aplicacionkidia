import 'package:flutter/material.dart';
import 'package:kidia/src/features/home/presentation/pages/app_info_page.dart';
import 'package:kidia/src/features/home/presentation/pages/areas_of_opportunity_page.dart';
import 'package:kidia/src/features/home/presentation/pages/report_page.dart';
import 'package:kidia/src/features/home/presentation/pages/settings_page.dart';
import '../../../../core/constants/palette.dart';

class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Palette.primaryColor, Colors.blueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(
                    30), // Ajusta el padding para modificar el tamaño de la silueta
                child: Image.asset(
                  'assets/images/logo/kidia_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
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
            leading: const Icon(Icons.bar_chart),
            title: const Text('Avance/Historico'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.report),
            title: const Text('Informe/Reportes'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InformePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.emoji_objects),
            title: const Text('Áreas de oportunidad'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AreasOfOpportunityPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Información de la App'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AppInfoPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
