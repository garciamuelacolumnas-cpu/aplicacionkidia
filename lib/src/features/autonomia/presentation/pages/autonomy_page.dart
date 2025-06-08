import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kidia/injection_container.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/autonomia/data/services/openai_service.dart';
import 'package:kidia/src/features/autonomia/domain/entities/therapy_activity.dart';
import 'package:kidia/src/features/autonomia/presentation/widgets/response_bubble.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  TabController? _tabController;
  File? _selectedImage;
  List<TherapyActivity>? photoTherapySuggestions;
  List<TherapyActivity>? descriptionTherapySuggestions;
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
    descriptionFocusNode.dispose();
    super.dispose();
  }

  Future<void> _processImage() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
    final XFile? x = await _picker.pickImage(source: ImageSource.camera);
    if (x != null) {
      setState(() {
        _isLoading = true;
        _selectedImage = File(x.path);
      });
      photoTherapySuggestions = await openAIService
          .generateTherapySuggestionsFromImage(_selectedImage!);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _generateTherapyFromDescription() async {
    final txt = descriptionController.text.trim();
    if (txt.isEmpty) return;
    setState(() => _isLoading = true);
    descriptionTherapySuggestions =
        await openAIService.generateTherapySuggestionsFromText(txt);
    setState(() => _isLoading = false);
  }

  Widget _buildPhotoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
              ],
            ),
            child: const Text(
              "Toma una foto del espacio donde el paciente realizará la actividad. Incluye todos los objetos útiles dentro del marco:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _processImage,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                gradient: _selectedImage == null
                    ? LinearGradient(
                        colors: [
                          Palette.primaryColor.withOpacity(0.1),
                          Colors.white,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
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
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00A67E),
                    Color(0xFF00C58C),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
            ResponseBubble(
              activities: photoTherapySuggestions!,
              isPhotoBased: true,
              authProvider: authProvider,
              supabase: supabase,
              descriptionFocusNode: descriptionFocusNode,
              flutterTts: flutterTts,
              isPlaying: isPlaying,
              isRestart: isRestart,
              onSetIsPlaying: (value) {
                setState(() {
                  isPlaying = value;
                });
              },
              onSetIsRestart: (value) {
                setState(() {
                  isRestart = value;
                });
              },
            ),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
              ],
            ),
            child: const Text(
              "Describe el ambiente donde el paciente realizará la actividad. Sé lo más detallado posible:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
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
            ResponseBubble(
              activities: descriptionTherapySuggestions!,
              isPhotoBased: false,
              authProvider: authProvider,
              supabase: supabase,
              descriptionFocusNode: descriptionFocusNode,
              flutterTts: flutterTts,
              isPlaying: isPlaying,
              isRestart: isRestart,
              onSetIsPlaying: (value) {
                setState(() {
                  isPlaying = value;
                });
              },
              onSetIsRestart: (value) {
                setState(() {
                  isRestart = value;
                });
              },
            ),
        ],
      ),
    );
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
          indicatorPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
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
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.4),
                blurRadius: 10,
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
            colors: [Colors.white, Color(0xffB3E5FC)],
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
}
