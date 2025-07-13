import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:kidia/src/features/autonomia/domain/entities/therapy_activity.dart';

import 'typewriter_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kidia/src/core/constants/palette.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';

class ResponseBubble extends StatefulWidget {
  final List<TherapyActivity> activities;
  final bool isPhotoBased;
  final AuthProvider authProvider;
  final SupabaseClient supabase;
  final FocusNode descriptionFocusNode;
  final FlutterTts flutterTts;
  final bool isPlaying;
  final bool isRestart;
  final ValueChanged<bool> onSetIsPlaying;
  final ValueChanged<bool> onSetIsRestart;

  const ResponseBubble({
    Key? key,
    required this.activities,
    required this.isPhotoBased,
    required this.authProvider,
    required this.supabase,
    required this.descriptionFocusNode,
    required this.flutterTts,
    required this.isPlaying,
    required this.isRestart,
    required this.onSetIsPlaying,
    required this.onSetIsRestart,
  }) : super(key: key);

  @override
  State<ResponseBubble> createState() => _ResponseBubbleState();
}

class _ResponseBubbleState extends State<ResponseBubble> {
  @override
  Widget build(BuildContext context) {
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
              Text(
                "powered_by_openai".tr(),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TypewriterText(
            text: widget.isPhotoBased
                ? 'activities_based_on_photo'.tr()
                : 'activities_based_on_description'.tr(),
            textStyle: const TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          ...widget.activities.map((activity) {
            final String nombre = activity.nombre;
            final String descripcion = activity.descripcion;
            final List<String> objetos = activity.detectedObjects ?? [];
            final String objetosText = objetos.join(', ');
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
                    TypewriterText(
                      text: nombre,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TypewriterText(
                      text: descripcion,
                      textStyle: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                    if (widget.isPhotoBased) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          color: Colors.white24,
                          thickness: 1,
                          height: 1,
                        ),
                      ),
                      TypewriterText(
                        text: '${'objects_to_use'.tr()} $objetosText',
                        textStyle: const TextStyle(
                          color: Colors.white60,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Future<void> _recordAutonomiaActivity() async {
    // Verificamos que el usuario esté autenticado.
    await widget.authProvider.checkCurrentUser();
    final String userId = widget.authProvider.currentUser!.id;

    // 1. Crear el registro de actividad.
    final List<dynamic> activityRecord = [
      "Autonomía",
      100,
      DateTime.now().millisecondsSinceEpoch,
    ];

    // 2. Leer las actividades actuales del usuario.
    final existingResponse = await widget.supabase
        .from('user_progress_profiles')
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
    final List<Map<String, dynamic>> updatedActivities = [
      ...currentActivities,
      {
        'area': activityRecord[0],
        'score': activityRecord[1],
        'timestamp': activityRecord[2],
      },
    ];
    // 4. Actualizar la columna 'activities' en la tabla.
    // Como la columna está definida para almacenar un array de string (en formato JSON),
    // se codifica el array resultante a JSON.
    final response = await widget.supabase
        .from('user_progress_profiles')
        .update({'activities': updatedActivities}).eq('id', userId);

    // La respuesta es un Map (PostgrestMap).
    Map<String, dynamic>? resMap = response as Map<String, dynamic>?;

    if (resMap == null || resMap.containsKey('error')) {
      final errorMessage = resMap?['error'] ?? 'Respuesta nula';
      print("Error al guardar actividad de Autonomía: $errorMessage");
    } else {
      print("Actividad de Autonomía guardada correctamente en Supabase.");
    }
  }

  void _showActivityDetails(TherapyActivity activity) {
    final name = activity.nombre;
    final description = activity.descripcion;
    final steps = activity.pasos;

    if (widget.descriptionFocusNode.hasFocus) {
      widget.descriptionFocusNode.unfocus();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBottomSheet) {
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
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
                    Text(
                      "steps".tr(),
                      style: const TextStyle(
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
                                step.toString(),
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
                            if (widget.isPlaying) {
                              await widget.flutterTts.pause();
                            } else {
                              await widget.flutterTts
                                  .setLanguage("tts_language".tr());
                              await widget.flutterTts.setPitch(1.0);
                              await widget.flutterTts.setIosAudioCategory(
                                IosTextToSpeechAudioCategory.playback,
                                [
                                  IosTextToSpeechAudioCategoryOptions
                                      .defaultToSpeaker,
                                  IosTextToSpeechAudioCategoryOptions
                                      .allowBluetooth,
                                ],
                              );
                              if (widget.isRestart) {
                                await widget.flutterTts.stop();
                                setStateBottomSheet(() {
                                  widget.onSetIsRestart(false);
                                });
                              }
                              await widget.flutterTts.speak(
                                  "$name. $description. ${"steps".tr()} ${steps.join(', ')}");
                            }
                            setStateBottomSheet(() {
                              widget.onSetIsPlaying(!widget.isPlaying);
                            });
                          },
                          icon: Icon(
                            widget.isPlaying ? Icons.pause : Icons.volume_up,
                            color: Palette.secondaryColor,
                          ),
                          label: Text(
                            widget.isPlaying ? "pause".tr() : "listen".tr(),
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
                            await widget.flutterTts.stop();
                            await widget.flutterTts
                                .setLanguage("tts_language".tr());
                            await widget.flutterTts.setPitch(1.0);
                            await widget.flutterTts.speak(
                                "$name. $description. ${"steps".tr()} ${steps.join(', ')}");
                            setStateBottomSheet(() {
                              widget.onSetIsPlaying(true);
                              widget.onSetIsRestart(true);
                            });
                          },
                          icon: const Icon(Icons.replay,
                              color: Palette.primaryColor),
                          label: Text(
                            "from_the_beginning".tr(),
                            style: const TextStyle(color: Palette.primaryColor),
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
      if (widget.isPlaying) {
        await widget.flutterTts.stop();
      }
      setState(() {
        widget.descriptionFocusNode.unfocus();
        widget.onSetIsPlaying(false);
        widget.onSetIsRestart(true);
      });
    });
  }
}
