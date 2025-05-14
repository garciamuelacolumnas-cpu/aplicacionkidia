import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:kidia/src/features/auth/presentation/widgets/password_field.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_date_field.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_dropdown_field.dart';
import 'package:kidia/src/features/auth/presentation/widgets/area_checkbox_list.dart';
import 'package:kidia/src/features/auth/presentation/widgets/area_detail_field.dart';
import 'package:kidia/src/features/auth/presentation/widgets/profile_image_picker.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:kidia/src/features/auth/data/supabase_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  _RegisterFormState createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final SupabaseService supabaseService = SupabaseService();

  final nombreTutorController = TextEditingController();
  final apellidosTutorController = TextEditingController();
  final nombrePacienteController = TextEditingController();
  final apellidoPacienteController = TextEditingController();
  final nombreUsuarioController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final fechaNacimientoController = TextEditingController();
  final otraController = TextEditingController();
  final nivelAutismoController = TextEditingController();

  File? _profileImage;
  String avatarUrl =
      "https://wkzucoessridiczxnpdx.supabase.co/storage/v1/object/public/profile_photos//user_default.png";

  final List<String> areas = [
    'Autonomía',
    'Cognitiva',
    'Educacional',
    'Comprensión',
    'Comunicación',
    'Conducta',
    'Emociones',
    'Lenguaje',
    'Sensorial',
  ];
  final Map<String, bool> selectedAreas = {};

  final Map<String, TextEditingController> areaDetailControllers = {};

  int _currentPage = 0;
  late PageController _pageController;
  int _fourthPageCurrentIndex = 0;
  late PageController _fourthPageController;
  bool _termsAccepted = false;
  bool _isLoading = false;
  late TapGestureRecognizer _termsRecognizer;
  late TapGestureRecognizer _conditionsRecognizer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fourthPageController = PageController();

    for (var area in areas) {
      selectedAreas[area] = false;
    }

    for (var area in areas) {
      areaDetailControllers[area] = TextEditingController();
    }

    _termsRecognizer = TapGestureRecognizer()..onTap = _openTermsUrl;
    _conditionsRecognizer = TapGestureRecognizer()..onTap = _openConditionUrl;
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _conditionsRecognizer.dispose();
    nombreTutorController.dispose();
    apellidosTutorController.dispose();
    nombrePacienteController.dispose();
    apellidoPacienteController.dispose();
    nombreUsuarioController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fechaNacimientoController.dispose();
    otraController.dispose();
    nivelAutismoController.dispose();
    _fourthPageController.dispose();
    _pageController.dispose();
    for (var controller in areaDetailControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _openTermsUrl() async {
    final Uri url =
        Uri.parse('https://elcalvin14.github.io/politics.kidia.github.io/');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  void _openConditionUrl() async {
    final Uri url =
        Uri.parse('https://elcalvin14.github.io/politics.kidia.github.io/');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      try {
        if (supabaseService.client.auth.currentUser == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No estás autenticado')),
          );
          return;
        }
        final File file = File(image.path);

        final String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${supabaseService.client.auth.currentUser?.id}.jpg';
        await supabaseService.client.storage.from('profile_photos').upload(
              fileName,
              file,
            );

        final String publicUrl = supabaseService.client.storage
            .from('profile_photos')
            .getPublicUrl(fileName);

        setState(() {
          _profileImage = file;
          avatarUrl = publicUrl;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Imagen subida exitosamente')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al subir la imagen: $e')),
        );
        print(e);
      }
    }
  }

  void _showDatePicker() {
    DatePicker.showDatePicker(
      context,
      showTitleActions: true,
      locale: LocaleType.es,
      minTime: DateTime(1900, 1, 1),
      maxTime: DateTime.now(),
      onConfirm: (date) {
        setState(() {
          fechaNacimientoController.text =
              '${date.day}/${date.month}/${date.year}';
        });
      },
      currentTime: DateTime.now().subtract(const Duration(days: 365 * 18)),
    );
  }

  Future<void> _selectFechaNacimiento() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2015),
      firstDate: DateTime(2000),
      lastDate: DateTime(2020),
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('dd/MM/yyyy').format(pickedDate);
      setState(() {
        fechaNacimientoController.text = formattedDate;
      });
    }
  }

  void _nextPage() {
    if (_currentPage < 3) {
      setState(() {
        _currentPage++;
        if (_currentPage == 3) {
          _fourthPageCurrentIndex = 0;
        }
      });
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateFirstPage() {
    if (nombreTutorController.text.isEmpty ||
        apellidosTutorController.text.isEmpty ||
        nombrePacienteController.text.isEmpty ||
        apellidoPacienteController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos')),
      );
      return false;
    }
    return true;
  }

  bool _validateSecondPage() {
    if (nombreUsuarioController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos')),
      );
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return false;
    }

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Debes aceptar los términos y condiciones')),
      );
      return false;
    }

    // Validar el correo electrónico
    final String email = nombreUsuarioController.text;
    final RegExp emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor, ingresa un correo electrónico válido')),
      );
      return false;
    }

    return true;
  }

  bool _validateThirdPage() {
    if (fechaNacimientoController.text.isEmpty ||
        nivelAutismoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos')),
      );
      return false;
    }
    return true;
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final String userId = supabaseService.client.auth.currentUser!.id;
      final String nombreTutor = nombreTutorController.text;
      final String apellidosTutor = apellidosTutorController.text;
      final String nombrePaciente = nombrePacienteController.text;
      final String apellidoPaciente = apellidoPacienteController.text;
      final String email = nombreUsuarioController.text;
      final List<String> areasSeleccionadas = selectedAreas.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();
      final String nivelAutismo = nivelAutismoController.text;
      final DateTime timestamp = DateTime.now();
      final DateFormat dateFormat = DateFormat('dd/MM/yyyy'); // <- corregido
      final DateTime timestampBirth =
          dateFormat.parse(fechaNacimientoController.text).toUtc();

      // Datos para la tabla 'profiles'
      final Map<String, dynamic> profileData = {
        'id': userId,
        'email': email,
        'tutorname': nombreTutor,
        'tutorlastname': apellidosTutor,
        'username': nombrePaciente,
        'userlastname': apellidoPaciente,
        'avatar_url': avatarUrl,
        'register': true,
        'birthday': timestampBirth.toIso8601String(),
        'updated_at': timestamp.toIso8601String(),
      };

      // Datos para la tabla 'user_progress_profiles'
      final Map<String, dynamic> progressData = {
        'id': userId,
        'specialist_id': null, // inicializar si aplica
        'opportunity_areas': areasSeleccionadas,
        'area_details': {
          for (var area in areasSeleccionadas)
            area: areaDetailControllers[area]?.text ?? ""
        },
        'activities': '[]', // inicialmente vacío
        'level': nivelAutismo,
        'created_at': timestamp.toIso8601String(),
      };

      // Inserción simultánea
      await Future.wait([
        supabaseService.client.from('profiles').upsert(profileData),
        supabaseService.client
            .from('user_progress_profiles')
            .upsert(progressData),
      ]);

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const PatientHomePage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      print(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Widget> _buildPages() {
    return [
      _buildFirstPage(),
      _buildSecondPage(),
      _buildThirdPage(),
      _buildFourthPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Palette.primaryColor,
      child: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _buildPages(),
      ),
    );
  }

  Widget _buildFirstPage() {
    return Column(
      children: [
        const SizedBox(height: 25),
        Image.asset(
          'assets/images/logo/kidia_logo2.png',
          width: 220,
          height: 220,
        ),
        Text(
          'Registro',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _buildPageContainer(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CustomTextField(
                    labelText: 'Nombre(s) del tutor',
                    hintText: '(Luis Jeronimo)',
                    controller: nombreTutorController,
                  ),
                  CustomTextField(
                    labelText: 'Apellidos del tutor',
                    hintText: '(Loera Moreno)',
                    controller: apellidosTutorController,
                  ),
                  CustomTextField(
                    labelText: 'Nombre(s) del paciente',
                    hintText: '(Victor Eduardo)',
                    controller: nombrePacienteController,
                  ),
                  CustomTextField(
                    labelText: 'Apellidos del paciente',
                    hintText: '(Acosta Villalon)',
                    controller: apellidoPacienteController,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 15),
                    ),
                    onPressed: () {
                      if (_validateFirstPage()) {
                        _nextPage();
                      }
                    },
                    child: Text(
                      'Siguiente',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondPage() {
    return Column(
      children: [
        const SizedBox(height: 25),
        Image.asset(
          'assets/images/logo/kidia_logo2.png',
          width: 250,
          height: 250,
        ),
        Text(
          'Registro',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: SingleChildScrollView(
            child: _buildPageContainer(
              child: Column(
                children: [
                  CustomTextField(
                    labelText: 'Nombre de Usuario',
                    hintText: '(jeronimo1@gmail.com)',
                    controller: nombreUsuarioController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  PasswordField(
                    labelText: 'Contraseña',
                    controller: passwordController,
                  ),
                  PasswordField(
                    labelText: 'Confirmar Contraseña',
                    controller: confirmPasswordController,
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: _termsAccepted,
                        activeColor: Palette.primaryColor,
                        onChanged: (value) {
                          setState(() {
                            _termsAccepted = value ?? false;
                          });
                        },
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.black),
                            children: [
                              const TextSpan(text: 'Acepto '),
                              TextSpan(
                                  text: 'Términos ',
                                  style: const TextStyle(
                                    color: Palette.primaryColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _termsRecognizer),
                              const TextSpan(text: 'y '),
                              TextSpan(
                                  text: 'Condiciones de Servicio',
                                  style: const TextStyle(
                                    color: Palette.primaryColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _conditionsRecognizer),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 15),
                    ),
                    onPressed: () {
                      if (_validateSecondPage()) {
                        _nextPage();
                      }
                    },
                    child: Text(
                      'Siguiente',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  GestureDetector(
                    onTap: _previousPage,
                    child: Text(
                      'Volver',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Palette.primaryColor,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThirdPage() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.topRight,
          child: Image.asset(
            'assets/images/logo/kidia_logo.png',
            width: 150,
            height: 60,
          ),
        ),
        Text(
          'Personalizar perfil',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: Colors.white),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: _buildPageContainer(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: ProfileImagePicker(
                      imageFile: _profileImage,
                    ),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Text(
                      'Subir foto',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: Palette.primaryColor),
                    ),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: _showDatePicker,
                    child: AbsorbPointer(
                      child: CustomDateField(
                        labelText: 'Fecha de Nacimiento',
                        hintText: 'Seleccione la fecha',
                        controller: fechaNacimientoController,
                        onTap: _selectFechaNacimiento,
                      ),
                    ),
                  ),
                  Text(
                    'Áreas de oportunidad',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.black),
                  ),
                  Text(
                    'Selecciona',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(color: Colors.black),
                  ),
                  const SizedBox(height: 5),
                  AreaCheckboxList(
                    areas: areas,
                    selectedAreas: selectedAreas,
                    onChanged: (area, value) {
                      setState(() {
                        selectedAreas[area] = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomDropdownField(
                    labelText: 'Nivel de autismo diagnosticado',
                    hintText: 'Seleccione una opción',
                    controller: nivelAutismoController,
                    items: const ['Grado 1', 'Grado 2', 'Grado 3'],
                    onChanged: (value) {
                      setState(() {
                        nivelAutismoController.text = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 15),
                    ),
                    onPressed: () {
                      if (_validateThirdPage()) {
                        _nextPage();
                      }
                    },
                    child: Text(
                      'Siguiente',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: GestureDetector(
                      onTap: _previousPage,
                      child: Text(
                        'Volver',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Palette.primaryColor,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFourthPage() {
    List<List<String>> areaChunks = _getSelectedAreasChunks();
    int numberOfPages = areaChunks.length;

    return Column(
      children: [
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.topRight,
          child: Image.asset(
            'assets/images/logo/kidia_logo.png',
            width: 130,
            height: 50,
          ),
        ),
        Text(
          'Áreas de oportunidad',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: Colors.white),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: _buildPageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Texto de introducción
                  Text(
                    'Descríbenos con mayor detalle las áreas de oportunidad seleccionadas con el fin de personalizar las actividades recomendadas en la aplicación móvil.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.black),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 445,
                    child: PageView.builder(
                      controller: _fourthPageController,
                      itemCount: numberOfPages,
                      onPageChanged: (index) {
                        setState(() {
                          _fourthPageCurrentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            for (String area in areaChunks[index])
                              AreaDetailField(
                                areaName: area,
                                controller: areaDetailControllers[area]!,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Mostrar los puntos solo si hay más de una página
                  if (numberOfPages > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(numberOfPages, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _fourthPageCurrentIndex == index
                                ? Colors.blue
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        );
                      }),
                    ),
                  const SizedBox(height: 10),
                  // Botón de navegación o "Guardar"
                  if (_fourthPageCurrentIndex < numberOfPages - 1)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(20),
                        backgroundColor: Palette.primaryColor,
                      ),
                      onPressed: () {
                        _fourthPageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      child:
                          const Icon(Icons.arrow_forward, color: Colors.white),
                    )
                  else
                    // En la última página, mostrar el botón "Guardar"
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Palette.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 80, vertical: 15),
                      ),
                      onPressed: _isLoading ? null : _saveProfile,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              'Guardar',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                    ),
                  const SizedBox(height: 5),
                  GestureDetector(
                    onTap: _previousPage,
                    child: Text(
                      'Volver',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Palette.primaryColor,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: child,
        ),
      ),
    );
  }

  List<List<String>> _getSelectedAreasChunks() {
    List<String> selectedAreaNames = selectedAreas.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    int chunkSize = 4;
    int len = selectedAreaNames.length;
    List<List<String>> chunks = [];
    for (int i = 0; i < len; i += chunkSize) {
      chunks.add(selectedAreaNames.sublist(
          i, i + chunkSize > len ? len : i + chunkSize));
    }
    return chunks;
  }
}
