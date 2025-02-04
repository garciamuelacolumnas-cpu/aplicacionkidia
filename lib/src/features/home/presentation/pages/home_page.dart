// lib/src/features/home/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:kidia/src/features/activities/presentation/pages/autonomy_page.dart';
import 'package:kidia/src/features/activities/presentation/pages/educational_activities.dart';
import 'package:kidia/src/features/activities/presentation/pages/languaje_page.dart';
import 'package:kidia/src/features/auth/data/supabase_service.dart';
import 'package:kidia/src/features/auth/presentation/pages/login_page.dart';
import 'package:kidia/src/features/home/presentation/widgets/category_button.dart';
import 'package:kidia/src/features/home/presentation/widgets/side_menu.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SupabaseService supabaseService = SupabaseService();

  bool _isLoading = false;
  String? avatarUrl;
  String? avatarEmail;
  String? avatarName;
  String? avatarLastName;
  List<String> opportunityAreas = [];

  // Cargar datos del perfil
  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      try {
        final response = await supabaseService.client
            .from('profiles')
            .select()
            .eq('id', userId)
            .single();

        setState(() {
          avatarUrl = response['avatar_url'];
          avatarEmail = response['email'];
          avatarName = response['username'];
          avatarLastName = response['userlastname'];
          opportunityAreas =
              List<String>.from(response['opportunity_areas'] ?? []);
        });
      } catch (error) {
        // Manejo de errores
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar el perfil: $error')),
        );
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  void _navigateToCategory(String category) {
    switch (category) {
      case 'Educacional':
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LetterDrawingPage(),
            ));
        break;
      case 'Autonomía':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AutonomiaPage()));
        break;
      case 'Emociones':
        null;
        break;
      case 'Lenguaje':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const LenguajePage()));
        break;
      case 'Sensorial':
        Navigator.pushNamed(context, '/sensorial');
        break;
      case 'Conducta':
        Navigator.pushNamed(context, '/conducta');
        break;
      case 'Comprensión':
        Navigator.pushNamed(context, '/comprension');
        break;
      default:
        break;
    }
  }

  String _locationImagePath(String category) {
    switch (category) {
      case 'Educacional':
        return 'assets/images/academic_logo.png';
      case 'Autonomía':
        return 'assets/images/autonomy_logo.png';
      case 'Emociones':
        return 'assets/images/emotion_logo.png';
      case 'Lenguaje':
        return 'assets/images/languaje_logo.png';
      case 'Sensorial':
        return 'assets/images/sensorial_logo.png';
      case 'Conducta':
        return 'assets/images/conduct_logo.png';
      case 'Comprensión':
        return 'assets/images/comprehension_logo.png';
      default:
        return 'assets/images/comprehension_logo.png';
    }
  }

  void _showProfilePopup() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      avatarUrl != null ? NetworkImage(avatarUrl!) : null,
                  child: avatarUrl == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                const SizedBox(height: 10),
                if (avatarEmail != null)
                  Text(
                    avatarEmail!,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                const SizedBox(height: 10),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Divider(height: 2, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                if (avatarName != null)
                  Text(
                    "$avatarName $avatarLastName",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _confirmSignOut,
                  icon: const Icon(Icons.logout, color: Palette.secondaryColor),
                  label: const Text('Cerrar Sesión',
                      style: TextStyle(color: Palette.secondaryColor)),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: Palette.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.primaryColor,
        leading: Builder(builder: (context) {
          return IconButton(
            icon: const Icon(
              Icons.menu,
              size: 40,
            ),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          );
        }),
        actions: [
          avatarUrl != null
              ? GestureDetector(
                  onTap: _showProfilePopup,
                  child: CircleAvatar(
                    backgroundImage: NetworkImage(avatarUrl!),
                  ),
                )
              : const CircularProgressIndicator(),
          const SizedBox(width: 10)
        ],
      ),
      drawer: const SideMenu(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Bienvenido $avatarName',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    '¡Vamos a practicar!',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 20),
                  ...opportunityAreas.map((area) {
                    return Column(
                      children: [
                        CategoryButton(
                          imagePath: _locationImagePath(area),
                          text: area,
                          onPressed: () {
                            _navigateToCategory(area);
                          },
                        ),
                        const SizedBox(
                          height: 10,
                        )
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar cierre de sesión'),
          content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cerrar Sesión'),
            ),
          ],
        );
      },
    );

    if (shouldSignOut == true) {
      await Supabase.instance.client.auth.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }
}
