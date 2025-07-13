import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/features/auth/presentation/pages/register_page.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/palette.dart';
import '../providers/auth_provider.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _navigated = false;
  bool isSpecialist = false;

  static const Color defaultBg = Color(0xFF0D47A1);
  static const Color specialistBg = Color(0xFF2E7D32);

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.currentUser != null && !_navigated) {
      _navigated = true;
      final isRegistered = await authProvider.isUserRegistered();

      if (isRegistered) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const PatientHomePage()),
          );
        });
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RegisterPage()),
        );
      }
    }
  }

  /// EJEMPLO: Aquí podrías implementar la lógica real de Google Sign-In
  /// o dejarlo como placeholder.
  Future<void> _handleGoogleSignIn() async {
    // TODO: Lógica real de Google Sign-In
    // Por ahora, solo un print para verificar que se presionó el botón.
    debugPrint("Botón de Google presionado");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(builder: (context, authProvider, child) {
        // Si el usuario ha iniciado sesión, navegar a HomePage
        if (authProvider.currentUser != null && !_navigated) {
          _navigated = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const PatientHomePage()),
            );
          });
        }

        return Stack(
          children: [
            Container(
              color: isSpecialist ? specialistBg : defaultBg,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // LOGO KIDIA
                      Image.asset(
                        'assets/images/logo/kidia_logo2.png',
                        width: 250,
                        height: 200,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 60.0),
                        child: Divider(color: Colors.white),
                      ),
                      const SizedBox(height: 15),
                      // TEXTO BIENVENIDO
                      Text(
                        isSpecialist ? 'specialist'.tr() : 'welcome_main'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 15),
                      if (isSpecialist)
                        const Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.local_hospital,
                                    size: 40, color: Colors.white),
                                SizedBox(width: 12),
                                Icon(Icons.medical_services,
                                    size: 40, color: Colors.white),
                                SizedBox(width: 12),
                                Icon(Icons.healing,
                                    size: 40, color: Colors.white),
                              ],
                            ),
                            SizedBox(height: 15),
                          ],
                        ),
                      // FORM LOGIN
                      ChangeNotifierProvider<AuthProvider>.value(
                        value: sl<AuthProvider>(),
                        child: LoginForm(
                          onSpecialistTap: () {
                            setState(() {
                              if (!isSpecialist) {
                                isSpecialist = true;
                              } else {
                                isSpecialist = false;
                              }
                            });
                          },
                          isSpecialist: isSpecialist,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // BOTÓN “CONTINUAR CON GOOGLE”
                      // (puedes usar ElevatedButton, OutlinedButton, etc.)
                      /*OutlinedButton.icon(
                        onPressed: _handleGoogleSignIn,
                        icon: Image.asset(
                          // Asegúrate de tener este ícono en tu carpeta 'assets/images'
                          'assets/images/logo/google_logo.png',
                          width: 24,
                          height: 24,
                        ),
                        label: const Text(
                          "Continuar con Google",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side:
                              const BorderSide(color: Colors.white, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 20),
                        ),
                      ),
                      */
                    ],
                  ),
                ),
              ),
            ),
            // LOADING
            if (authProvider.isLoading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
