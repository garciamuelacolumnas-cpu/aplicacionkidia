import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/auth/presentation/pages/register_page.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:kidia/src/features/home/presentation/pages/specialist_home.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../injection_container.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthProvider authProvider;

  @override
  void initState() {
    super.initState();
    authProvider = sl<AuthProvider>();
    _navigate();
  }

  Future<void> _navigate() async {
    await authProvider.checkCurrentUser();

    if (authProvider.currentUser == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else {
      final specRow = await Supabase.instance.client
          .from('specialists')
          .select('id')
          .eq('id', authProvider.currentUser!.id)
          .maybeSingle();
      print(authProvider.currentUser!.id);

      if (specRow != null) {
        // Es especialista → SpecialistHome
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SpecialistHomePage()),
        );
        return;
      }
      // No es especialista
      final isRegistered = await authProvider.isUserRegistered();

      if (isRegistered) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const PatientHomePage()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RegisterPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Palette.secondaryColor,
      body: Center(
        child: SizedBox.shrink(),
      ),
    );
  }
}
