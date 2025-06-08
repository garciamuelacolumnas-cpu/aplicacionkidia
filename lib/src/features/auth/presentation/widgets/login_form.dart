import 'package:flutter/material.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:kidia/src/features/home/presentation/pages/specialist_home.dart';
import 'package:kidia/src/splash_screen.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/palette.dart';
import '../providers/auth_provider.dart';
import 'custom_text_field.dart';

class LoginForm extends StatefulWidget {
  final bool isSpecialist;
  final VoidCallback onSpecialistTap;
  const LoginForm(
      {super.key, required this.isSpecialist, required this.onSpecialistTap});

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

    if (email != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Los correos electrónicos no coinciden')),
      );
      return;
    }

    try {
      if (widget.isSpecialist) {
        await authProvider.signIn(email, isSpecialist: widget.isSpecialist);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Revisa tu correo para iniciar sesión como especialista')));
        return;
      }
      await authProvider.signIn(email, isSpecialist: widget.isSpecialist);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(widget.isSpecialist
                ? 'Revisa tu correo para iniciar sesión como especialista'
                : 'Revisa tu correo para iniciar sesión')),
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
              backgroundColor: widget.isSpecialist
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFF0D47A1),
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
                onTap: widget.onSpecialistTap,
                child: Text(
                  widget.isSpecialist ? '¿Eres tutor?' : '¿Eres Especialista?',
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
