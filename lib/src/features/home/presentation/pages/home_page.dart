// lib/src/features/home/presentation/pages/home_page.dart
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/services/connectivity_service.dart';
import 'package:kidia/src/features/autonomia/presentation/pages/autonomy_page.dart';
import 'package:kidia/src/features/auth/data/supabase_service.dart';
import 'package:kidia/src/features/communication/presentation/pages/communication_page.dart';
import 'package:kidia/src/features/comprehension/presentation/pages/comprehension_page.dart';
import 'package:kidia/src/features/home/presentation/pages/offline_communication_page.dart';
import 'package:kidia/src/features/home/presentation/pages/offline_languaje_page.dart';
import 'package:kidia/src/features/home/presentation/widgets/category_button_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kidia/src/features/educational/presentation/pages/educational_page.dart';
import 'package:kidia/src/features/emotions/presentation/pages/emotions_page.dart';
import 'package:kidia/src/features/home/presentation/widgets/category_button.dart';
import 'package:kidia/src/features/home/presentation/widgets/profile_popup.dart';
import 'package:kidia/src/features/home/presentation/widgets/side_menu.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/language/presentation/pages/language_page.dart';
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
  String? avatarTutorName;
  String? avatarTutorLastName;
  int? avatarAge;
  List<String> opportunityAreas = [];
  late final ConnectivityService connService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    connService = context.read<ConnectivityService>();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId != null) {
      try {
        // Obtiene los datos básicos del perfil desde "profiles"
        final profileResponse = await supabaseService.client
            .from('profiles')
            .select()
            .eq('id', userId)
            .single();

        // Obtiene las opportunity_areas desde "user_progress_profiles"
        final progressResponse = await supabaseService.client
            .from('user_progress_profiles')
            .select('opportunity_areas')
            .eq('id', userId)
            .single();

        setState(() {
          avatarUrl = profileResponse['avatar_url'];
          avatarEmail = profileResponse['email'];
          avatarName = profileResponse['username'];
          avatarLastName = profileResponse['userlastname'];
          avatarTutorName = profileResponse['tutorname'];
          avatarTutorLastName = profileResponse['tutorlastname'];
          final age = profileResponse['birthday'];
          if (age != null) {
            final birthDate = DateTime.parse(age);
            final now = DateTime.now();
            final calculatedAge = now.year -
                birthDate.year -
                ((now.month < birthDate.month ||
                        (now.month == birthDate.month &&
                            now.day < birthDate.day))
                    ? 1
                    : 0);
            avatarAge = calculatedAge;
          }
          avatarUid = userId;
          opportunityAreas =
              List<String>.from(progressResponse['opportunity_areas'] ?? []);
        });
      } catch (error) {
        if (!mounted) return;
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

  void _navigateToCategory(String category) async {
    final online = await connService.isOnline;

    switch (category) {
      case 'Educacional':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const EducationalPage()));
        break;
      case 'Autonomía':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AutonomiaPage()));
        break;
      case 'Emociones':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const EmotionsPage()));
        break;
      case 'Lenguaje':
        if (online) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const LanguagePage())); // Versión online
        } else {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const OfflineLanguagePage())); // Offline
        }
        break;
      case 'Sensorial':
        Navigator.pushNamed(context, '/sensorial');
        break;
      case 'Conducta':
        Navigator.pushNamed(context, '/conducta');
        break;
      case 'Comprensión':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ComprehensionPage()));
        break;
      case 'Comunicación':
        if (online) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const CommunicationPage())); // Versión online
        } else {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const OfflineCommunicationPage())); // Offline
        }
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
        return 'assets/images/emotion_logo.jpg';
      case 'Lenguaje':
        return 'assets/images/languaje_logo.png';
      case 'Sensorial':
        return 'assets/images/sensorial_logo.png';
      case 'Conducta':
        return 'assets/images/conduct_logo.png';
      case 'Comprensión':
        return 'assets/images/comprehension_logo.jpg';
      case 'Comunicación':
        return 'assets/images/comunication_logo.jpg';
      default:
        return 'assets/images/comprehension_logo.jpg';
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
          tutorName: avatarTutorName ?? "",
          tutorLastName: avatarTutorLastName ?? "",
          age: avatarAge ?? 0,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
        stream: connService.onStatusChange,
        initialData: true,
        builder: (context, snapshot) {
          final online = snapshot.data ?? true;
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
                      : GestureDetector(
                          onTap: null,
                          child: CircleAvatar(
                            backgroundColor: Palette.secondaryColor,
                            child: Icon(
                              Icons.person,
                              color: Palette.primaryColor,
                              size: MediaQuery.of(context).size.width * 0.08,
                            ),
                          )),
                  const SizedBox(width: 10)
                ],
              ),
              drawer: const SideMenu(),
              body: Column(children: [
                if (!online) ...[
                  Column(
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.wifi_off,
                            size: 64,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 16),
                          Column(
                            children: [
                              Text(
                                'sin_conexion'.tr(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[600],
                                    ),
                              ),
                              Divider(
                                color: Colors.grey[600],
                                thickness: 2,
                                height: 2,
                                indent: 0,
                                endIndent: 0,
                              ),
                              Text(
                                'modelo_qwen'.tr(),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 16),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ...opportunityAreas.map((area) {
                        final isEnabled =
                            area == 'Comunicación' || area == 'Lenguaje';
                        return Opacity(
                          opacity: isEnabled ? 0.9 : 0.3,
                          child: Column(
                            children: [
                              CategoryButton(
                                imagePath: _locationImagePath(area),
                                text: area,
                                onPressed: isEnabled
                                    ? () => _navigateToCategory(area)
                                    : () {},
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  )
                ] else ...[
                  _isLoading
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 24),
                            child: Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 270,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 180,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 10,
                                    children: List.generate(
                                        6,
                                        (_) =>
                                            const CategoryButtonPlaceholder()),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          child: Center(
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                Text(
                                  '${'hello_user'.tr()} $avatarName',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'welcome'.tr(),
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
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
                        ),
                ]
              ]));
        });
  }
}
