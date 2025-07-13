import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/features/home/presentation/pages/app_info_page.dart';
import 'package:kidia/src/features/home/presentation/pages/areas_of_opportunity_page.dart';
import 'package:kidia/src/features/home/presentation/pages/report_page.dart';
import 'package:kidia/src/features/home/presentation/pages/settings_page.dart';
import 'package:kidia/src/features/home/presentation/pages/who_we_are_page.dart';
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
            title: Text('home'.tr()),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: Text('progress_history'.tr()),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.report),
            title: Text('reports'.tr()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InformePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.emoji_objects),
            title: Text('opportunity_areas'.tr()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AreasOfOpportunityPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: Text("who_we_are".tr()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WhoWeArePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text('settings'.tr()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text('app_info'.tr()),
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
