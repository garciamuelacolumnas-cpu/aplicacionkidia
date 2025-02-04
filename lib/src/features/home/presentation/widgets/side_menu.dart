import 'package:flutter/material.dart';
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
              color: Palette.primaryColor,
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
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Avance'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.report),
            title: const Text('Informe'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.emoji_objects),
            title: const Text('Áreas de oportunidad'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Perfil'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Información de la App'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
