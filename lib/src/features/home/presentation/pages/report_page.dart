import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';

class InformePage extends StatefulWidget {
  const InformePage({super.key});

  @override
  State<InformePage> createState() => _InformePageState();
}

class _InformePageState extends State<InformePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _problemController = TextEditingController();
  final List<XFile> _attachments = [];
  final ImagePicker _picker = ImagePicker();
  bool _isSending = false;

  // Configuración SMTP (¡No expongas estas credenciales en producción!)
  final String smtpUsername = 'calvinloeraguitarra27@gmail.com';
  final String smtpPassword =
      'denw pmes hdvb arbk'; // Usa aquí tu app password de Gmail
  final String destinatario = 'kidia.tamps@gmail.com';

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _attachments.add(image);
      });
    }
  }

  Future<void> _sendEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSending = true;
    });

    final subject = "Informe de problema - ${_nameController.text}";
    final body = "Nombre: ${_nameController.text}\n"
        "Correo: ${_emailController.text}\n\n"
        "Problema:\n${_problemController.text}";

    // Configuramos el servidor SMTP (ejemplo con Gmail)
    final smtpServer = gmail(smtpUsername, smtpPassword);
    final message = Message()
      ..from = Address(smtpUsername, 'Kidia App')
      ..recipients.add(destinatario)
      ..subject = subject
      ..text = body
      ..attachments = _attachments
          .map((xFile) => FileAttachment(File(xFile.path)))
          .toList();

    try {
      final sendReport = await send(message, smtpServer);
      debugPrint('Mensaje enviado: $sendReport');

      // Si el SideMenu está abierto, se cierra.
      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
        Navigator.of(context).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("snackbar_report_success".tr()),
          backgroundColor: Colors.green,
        ),
      );
      // Espera un segundo y navega a la página principal.
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PatientHomePage()),
        (Route<dynamic> route) => false,
      );
    } on MailerException catch (e) {
      debugPrint("Fallo al enviar el mensaje: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${"snackbar_report_error".tr()} $e")),
      );
    }

    setState(() {
      _isSending = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _problemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("page_title_report".tr()),
        centerTitle: true,
        backgroundColor: Palette.primaryColor,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffE3F2FD), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Mensaje introductorio
                Card(
                  color: Colors.white.withOpacity(0.85),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "${"report_instructions".tr()}${"attach_photos_note".tr()}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Tarjeta del formulario con efecto glassmorphism
                Card(
                  color: Colors.white.withOpacity(0.75),
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Campo: Nombre Completo
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: "label_full_name".tr(),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Palette.primaryColor, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Colors.blueAccent, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "validator_full_name".tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Campo: Correo Electrónico
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: "label_email".tr(),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Palette.primaryColor, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Colors.blueAccent, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "validator_email_empty".tr();
                            }
                            if (!RegExp(
                                    r"^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
                                .hasMatch(value.trim())) {
                              return "validator_email_invalid".tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Campo: Descripción del Problema
                        TextFormField(
                          controller: _problemController,
                          decoration: InputDecoration(
                            labelText: "label_problem_description".tr(),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Palette.primaryColor, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Colors.blueAccent, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          maxLines: 5,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "validator_problem_description".tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Botón para adjuntar fotos
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.attach_file,
                                  color: Colors.white),
                              label: Text(
                                "button_attach_photo".tr(),
                                style: const TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "${_attachments.length} ${"attachments_count".tr()}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Botón para enviar el informe
                Center(
                  child: _isSending
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _sendEmail,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 16),
                            backgroundColor: Palette.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "button_submit_report".tr(),
                            style: const TextStyle(
                                fontSize: 18, color: Colors.white),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
