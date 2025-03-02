// lib/src/features/home/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:kidia/src/features/activities/presentation/pages/autonomy_page.dart';
import 'package:kidia/src/features/activities/presentation/pages/educational_activities.dart';
import 'package:kidia/src/features/activities/presentation/pages/languaje_page.dart';
import 'package:kidia/src/features/auth/data/supabase_service.dart';
import 'package:kidia/src/features/home/presentation/widgets/category_button.dart';
import 'package:kidia/src/features/home/presentation/widgets/profile_popup.dart';
import 'package:kidia/src/features/home/presentation/widgets/side_menu.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  @override
  State<PatientHomePage> createState() => _HomePageState();
}

class _HomePageState extends State<PatientHomePage> {
  final SupabaseService supabaseService = SupabaseService();

  bool _isLoading = false;
  String? avatarUrl;
  String? avatarUid;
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
          avatarUid = userId;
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
    if (avatarUid != null) {
      showDialog(
        context: context,
        builder: (context) => ProfilePopup(
          avatarUrl: avatarUrl ?? "",
          email: avatarEmail ?? "",
          name: avatarName ?? "",
          lastName: avatarLastName ?? "",
          uid: avatarUid!,
        ),
      );
    }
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
}
