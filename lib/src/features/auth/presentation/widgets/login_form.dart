import 'package:flutter/material.dart';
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
  final contrasenaPacienteController = TextEditingController();

  @override
  void dispose() {
    correoPacienteController.dispose();
    confirmaCorreoPacienteController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
/*
    if (correoPacienteController.text.trim() !=
        confirmaCorreoPacienteController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Los correos electrónicos no coinciden')),
      );
      return;
    }
*/
    try {
      await authProvider.signInwithPassword(
          correoPacienteController.text.trim(),
          contrasenaPacienteController.text.trim());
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
            obscureText: false,
          ),
          CustomTextField(
            labelText: 'Contraseña',
            hintText: '***************',
            controller: contrasenaPacienteController,
            obscureText: true,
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
            ),
          ),
          const SizedBox(height: 20),
          // Enlace para registrarse
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Text(
                '¿No tienes cuenta?',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: Colors.black),
              ),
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
            ],
          ),
        ],
      ),
    );
  }
}
