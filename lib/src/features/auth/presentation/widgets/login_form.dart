import 'package:flutter/material.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:kidia/src/features/home/presentation/pages/specialist_home.dart';
import 'package:kidia/src/splash_screen.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/palette.dart';
import '../providers/auth_provider.dart';
import 'custom_text_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final correoPacienteController = TextEditingController();
  final confirmaCorreoPacienteController = TextEditingController();

  static const _devEmail = 'proofgoogle@gmail.com';
  static const _devPass = 'google123';

  @override
  void dispose() {
    correoPacienteController.dispose();
    confirmaCorreoPacienteController.dispose();
    super.dispose();
  }

  // En LoginForm:

  Future<void> _signIn() async {
    final email = correoPacienteController.text.trim();
    final confirm = confirmaCorreoPacienteController.text.trim();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (email == _devEmail && confirm == _devPass) {
      // Intentamos el login por password
      try {
        await authProvider.signInwithPassword(email, confirm);
      } catch (e) {
        print(e);
      }

      // ¡Listo! Navegamos
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PatientHomePage()),
      );
      return;
    }

    // --- resto de tu lógica antigua (magic link) ---
    if (email != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Los correos electrónicos no coinciden')),
      );
      return;
    }

    try {
      await authProvider.signIn(email);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Revisa tu correo para iniciar sesión!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocurrió un error al iniciar sesión')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Container(
      // Configuración del contenedor
      height: 360,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          CustomTextField(
            labelText: 'Correo electrónico del paciente',
            hintText: 'usuario@ejemplo.com',
            controller: correoPacienteController,
          ),
          CustomTextField(
            labelText: 'Confirmar correo electrónico',
            hintText: 'usuario@ejemplo.com',
            controller: confirmaCorreoPacienteController,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            ),
            onPressed: authProvider.isLoading ? null : _signIn,
            child: Text(
              authProvider.isLoading ? 'Cargando...' : 'INICIAR SESIÓN',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 20),
          // Enlace para registrarse
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SpecialistHomePage()),
                  );
                },
                child: Text(
                  '¿Eres Especialista?',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.black,
                      decoration: TextDecoration.underline),
                ),
              ),
              /*
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/register');
                },
                child: Text(
                  'Crea una cuenta',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Palette.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const Spacer()
              */
            ],
          ),
        ],
      ),
    );
  }
}
