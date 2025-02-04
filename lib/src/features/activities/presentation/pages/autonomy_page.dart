import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/palette.dart';
import '../../../ai/data/services/openai_service.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AutonomiaPage extends StatefulWidget {
  const AutonomiaPage({super.key});

  @override
  State<AutonomiaPage> createState() => _AutonomiaPageState();
}

class _AutonomiaPageState extends State<AutonomiaPage>
    with SingleTickerProviderStateMixin {
  final OpenAIService openAIService = OpenAIService(
      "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");
  late final AuthProvider authProvider;
  final supabase = Supabase.instance.client;
  final TextEditingController descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  TabController? _tabController;
  File? _selectedImage;
  List<dynamic>? photoTherapySuggestions;
  List<dynamic>? descriptionTherapySuggestions;
  bool _isLoading = false;
  final FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  bool isRestart = true;
  final FocusNode descriptionFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    authProvider = sl<AuthProvider>();

    _tabController?.addListener(() {
      if (!_tabController!.indexIsChanging) {
        FocusScope.of(context).unfocus();
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _processImage() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Para un mejor ángulo, gire el dispositivo horizontalmente.",
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Icon(Icons.screen_rotation,
                  size: 40, color: Palette.primaryColor),
              const SizedBox(height: 20),
              const Text(
                "Asegúrese de incluir todos los objetos útiles en el marco de la foto.",
                style: TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Palette.primaryColor,
                ),
                child: const Text("Continuar",
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );

    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        photoTherapySuggestions = null;
      });

      setState(() {
        _isLoading = true;
      });

      const prompt =
          "Con base en la imagen proporcionada, genere dos sugerencias de terapia ocupacional. Las actividades deben centrarse en mejorar la autonomía del paciente con Autismo mediante tareas que puedan realizar en este entorno. Responde únicamente en formato JSON. El JSON debe ser un array de actividades, y cada actividad debe incluir: 'nombre', 'descripcion', 'pasos'. Ejemplo de salida: [{\"nombre\": \"Nombre de actividad\", \"descripcion\": \"Breve descripción\", \"pasos\": [\"Paso 1\", \"Paso 2\", etc.(pasos que necesarios)..]}]. No incluyas texto fuera del JSON.";

      final response = await openAIService.generateTherapySuggestions(prompt);

      setState(() {
        photoTherapySuggestions = response;
        print(photoTherapySuggestions);
        _isLoading = false;
      });
    }
  }

  Future<void> _generateTherapyFromDescription() async {
    setState(() {
      _isLoading = true;
    });

    final prompt =
        "Basado en la descripción proporcionada: ${descriptionController.text}, genere dos sugerencias de terapia ocupacional. Las actividades deben centrarse en mejorar la autonomía del paciente con Autismo mediante tareas que puedan realizar en este espacio. Responde únicamente en formato JSON. El JSON debe ser un array de actividades, y cada actividad debe incluir: 'nombre', 'descripcion', 'pasos'. Ejemplo de salida: [{\"nombre\": \"Nombre de actividad\", \"descripcion\": \"Breve descripción\", \"pasos\": [\"Paso 1\", \"Paso 2\", etc.(pasos que necesarios)..]}]. No incluyas texto fuera del JSON.";

    final response = await openAIService.generateTherapySuggestions(prompt);

    setState(() {
      descriptionTherapySuggestions = response;
      print(descriptionTherapySuggestions);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.primaryColor,
        elevation: 4.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(width: 8),
            Text(
              'Autonomía IA',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,

          /// Ajuste para "ensanchar" el indicador.
          indicatorPadding: const EdgeInsets.symmetric(
            horizontal: 12, // Hacia los costados
            vertical: 4, // Hacia arriba/abajo
          ),

          indicator: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.3),
                Colors.white.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),

            // Incrementa el blurRadius y opacidad para una sombra más "amplia"
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.4), // sube la opacidad
                blurRadius: 10, // mayor blur
                offset: const Offset(0, 4),
              ),
            ],
          ),

          unselectedLabelColor: Colors.white70,
          labelColor: Colors.white,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.camera_alt)),
            Tab(icon: Icon(Icons.description)),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xffE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPhotoTab(),
            _buildDescriptionTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tarjeta con texto instructivo
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                )
              ],
            ),
            child: const Text(
              "Toma una foto del espacio donde el paciente realizará la actividad. "
              "Incluye todos los objetos útiles dentro del marco:",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),

          // Contenedor para la imagen
          GestureDetector(
            onTap: _processImage,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                // Gradiente suave para cuando no hay imagen
                gradient: _selectedImage == null
                    ? LinearGradient(
                        colors: [
                          Palette.primaryColor.withOpacity(0.1),
                          Colors.white,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null, // Si ya hay imagen, se verá la foto, no este gradiente
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Palette.primaryColor,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Palette.primaryColor.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              // Reemplazamos el child para mostrar un diseño más atractivo
              child: _selectedImage == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          size: 60,
                          color: Palette.primaryColor.withOpacity(0.6),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Toca para tomar la foto",
                          style: TextStyle(
                            color: Palette.primaryColor.withOpacity(0.8),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),

          InkWell(
            onTap: _processImage,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                // Un degradado turquesa / teal al estilo ChatGPT
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00A67E), // turquesa oscuro
                    Color(0xFF00C58C), // turquesa claro
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo OpenAI (asegúrate de apuntar a tu asset correcto)
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Image.asset(
                      "assets/images/logo/opeai_logo.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Powered by OpenAI",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (photoTherapySuggestions != null)
            _buildResponseBubble(photoTherapySuggestions!, true),
        ],
      ),
    );
  }

  Widget _buildDescriptionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tarjeta con texto instructivo
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                )
              ],
            ),
            child: const Text(
              "Describe el ambiente donde el paciente realizará la actividad. "
              "Sé lo más detallado posible:",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),

          // TextField "Descripción"
          TextField(
            controller: descriptionController,
            focusNode: descriptionFocusNode,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Describe el ambiente...",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.grey, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.grey, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: Palette.primaryColor, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Botón "Enviar Descripción" con el color del AppBar
          ElevatedButton.icon(
            onPressed: () {
              FocusScope.of(context).unfocus();
              _generateTherapyFromDescription();
            },
            icon: const Icon(Icons.send, color: Colors.white),
            label: const Text("Enviar Descripción"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
            ),
          ),
          const SizedBox(height: 20),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (descriptionTherapySuggestions != null)
            _buildResponseBubble(descriptionTherapySuggestions!, false),
        ],
      ),
    );
  }

  Widget _buildResponseBubble(List<dynamic> activities, bool use) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo/opeai_logo.png',
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                "Powered by OpenAI",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Etiqueta de introducción
          Text(
            use
                ? 'Aquí están las actividades basadas en la imagen seleccionada:'
                : 'Aquí están las actividades basadas en el ambiente descrito:',
            style: const TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          // Mapeo de actividades
          ...activities.map((activity) {
            final nombre = activity['nombre'];
            final descripcion = activity['descripcion'];

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ElevatedButton(
                onPressed: () async {
                  await _recordAutonomiaActivity();
                  _showActivityDetails(activity);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  elevation: 3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descripcion,
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _showActivityDetails(Map<String, dynamic> activity) {
    final name = activity['nombre'];
    final description = activity['descripcion'];
    final steps = activity['pasos'] as List;
    if (descriptionFocusNode.hasFocus) {
      descriptionFocusNode.unfocus();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Palette.primaryColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/logo/opeai_logo.png',
                            width: 30,
                            height: 30,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Pasos:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...steps.map((step) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle,
                                color: Palette.secondaryColor, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            if (isPlaying) {
                              await flutterTts.pause();
                            } else {
                              await flutterTts.setLanguage("es-ES");
                              await flutterTts.setPitch(1.0);
                              if (isRestart) {
                                await flutterTts.stop();
                                setState(() => isRestart = false);
                              }
                              await flutterTts.speak(
                                  "$name. $description. Pasos: ${steps.join(', ')}");
                            }
                            setState(() {
                              isPlaying = !isPlaying;
                            });
                          },
                          icon: Icon(
                            isPlaying ? Icons.pause : Icons.volume_up,
                            color: Palette.secondaryColor,
                          ),
                          label: Text(
                            isPlaying ? "Pausar" : "Escuchar",
                            style:
                                const TextStyle(color: Palette.secondaryColor),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Palette.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await flutterTts.stop();
                            await flutterTts.setLanguage("es-ES");
                            await flutterTts.setPitch(1.0);
                            await flutterTts.speak(
                                "$name. $description. Pasos: ${steps.join(', ')}");
                            setState(() {
                              isPlaying = true;
                              isRestart = true;
                            });
                          },
                          icon: const Icon(Icons.replay,
                              color: Palette.primaryColor),
                          label: const Text(
                            "Desde el Principio",
                            style: TextStyle(color: Palette.primaryColor),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Palette.secondaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() async {
      if (isPlaying) {
        await flutterTts.stop();
      }
      setState(() {
        descriptionFocusNode.unfocus();
        isPlaying = false;
        isRestart = true;
      });
    });
  }

  Future<void> _recordAutonomiaActivity() async {
    // Verificamos que el usuario esté autenticado.
    await authProvider.checkCurrentUser();
    final String userId = authProvider.currentUser!.id;

    // 1. Crear el registro de actividad.
    final List<dynamic> activityRecord = [
      "Autonomía",
      100,
      DateTime.now().millisecondsSinceEpoch,
    ];

    // 2. Leer las actividades actuales del usuario.
    final existingResponse = await supabase
        .from('profiles')
        .select('activities')
        .eq('id', userId)
        .single();

    // La respuesta ya es un Map, pero el valor de 'activities' puede venir como JSON string o como lista.
    Map<String, dynamic>? existingData =
        existingResponse as Map<String, dynamic>?;

    List<dynamic> currentActivities = [];
    if (existingData != null && existingData.containsKey('activities')) {
      var activitiesValue = existingData['activities'];
      if (activitiesValue is String) {
        try {
          currentActivities = jsonDecode(activitiesValue) as List<dynamic>;
        } catch (e) {
          print("Error al parsear activities: $e");
          currentActivities = [];
        }
      } else if (activitiesValue is List) {
        currentActivities = activitiesValue;
      }
    }

    // 3. Concatenar las actividades existentes con el nuevo registro.
    final List<dynamic> updatedActivities = [
      ...currentActivities,
      activityRecord
    ];

    // 4. Actualizar la columna 'activities' en la tabla 'profiles'.
    // Como la columna está definida para almacenar un array de string (en formato JSON),
    // se codifica el array resultante a JSON.
    final response = await supabase
        .from('profiles')
        .update({'activities': jsonEncode(updatedActivities)}).eq('id', userId);

    // La respuesta es un Map (PostgrestMap).
    Map<String, dynamic>? resMap = response as Map<String, dynamic>?;

    if (resMap == null || resMap.containsKey('error')) {
      final errorMessage = resMap?['error'] ?? 'Respuesta nula';
      print("Error al guardar actividad de Autonomía: $errorMessage");
    } else {
      print("Actividad de Autonomía guardada correctamente en Supabase.");
    }
  }
}

class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? textStyle;

  const TypewriterText({required this.text, this.textStyle, Key? key})
      : super(key: key);

  @override
  _TypewriterTextState createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  String _visibleText = "";
  late Timer _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      if (_index < widget.text.length) {
        setState(() {
          _visibleText += widget.text[_index];
          _index++;
        });
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _visibleText,
      style: widget.textStyle,
    );
  }
}
