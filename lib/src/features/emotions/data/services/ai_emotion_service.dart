// lib/src/features/emotions/data/services/ai_emotion_service.dart

import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';
import '../../domain/entities/emotion_question.dart';

class AIEmotionService {
  final String apiKey;

  AIEmotionService(this.apiKey);

  /// Genera una pregunta emocional con 3 opciones y una imagen.
  Future<EmotionQuestion> generateQuestion() async {
    // 1) Llamada al endpoint de chat/completions para obtener opciones + índice
    final chatResponse = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'system',
            'content': '''
              ${'prompt'.tr()}
              Eres un asistente que genera preguntas de reconocimiento de emociones para niños con TEA (4–8 años). Tienes una lista amplia de emociones primarias y secundarias (por ejemplo: Feliz, Enojado, Sorprendido, Aburrido, Orgulloso, Confundido, etc.). Cada vez debes:
              1. Seleccionar **aleatoriamente** tres emociones distintas de esa lista.
              2. Asegurarte de que “Triste”, “Cansado” y “Asustado” aparezcan **a lo sumo una vez** entre las tres.
              3. Mezclar el orden para que no siempre salgan en la misma posición.
              4. Devolver **solo** un JSON con este formato, sin texto adicional:
              {
                "options": ["Emoción1","Emoción2","Emoción3"],
                "answerIndex": X
              }
              ${'prompt'.tr()}
            '''
          },
          {
            'role': 'user',
            'content':
                '{"options":["Feliz","Enojado","Asombrado"],"answerIndex":0}'
          }
        ],
        'max_tokens': 100,
        'temperature': 0.9,
      }),
    );

    if (chatResponse.statusCode != 200) {
      throw Exception(
          'OpenAI Chat error: ${chatResponse.statusCode} ${chatResponse.body}');
    }

    final chatJson =
        jsonDecode(utf8.decode(chatResponse.bodyBytes)) as Map<String, dynamic>;
    final rawContent =
        (chatJson['choices'] as List).first['message']['content'] as String;

    late final Map<String, dynamic> data;
    try {
      data = jsonDecode(rawContent.trim()) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('No pude parsear el JSON de OpenAI:\n$rawContent');
    }

    // 3) Ahora sí puedes indexar con strings
    final dynamic optionsRaw = data['options'];
    final List<String> options = <String>[
      if (optionsRaw is List)
        for (var e in optionsRaw) e.toString()
    ];

    // 4) Y el índice correcto
    final dynamic answerRaw = data['answerIndex'];
    final int correctIndex =
        answerRaw is int ? answerRaw : int.tryParse(answerRaw.toString()) ?? 0;

    // 2) Llamada al endpoint de images/generations para crear la imagen
    final imgResponse = await http.post(
      Uri.parse('https://api.openai.com/v1/images/generations'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'dall-e-3',
        'prompt': 'A 1024×1024 portrait of a child clearly expressing “${options[correctIndex]}” emotion, '
            'with highly exaggerated facial features (wide eyes, big smile or frown, raised eyebrows), '
            'photo-realistic style but warm and friendly, '
            'bright yet balanced colors, soft natural lighting, '
            'minimal background distractions (plain softly blurred backdrop), no text',
        'n': 1,
        'size': '1024x1024',
      }),
    );

    if (imgResponse.statusCode != 200) {
      throw Exception(
          'OpenAI Image error: ${imgResponse.statusCode} ${imgResponse.body}');
    }

    final imgJson =
        jsonDecode(utf8.decode(imgResponse.bodyBytes)) as Map<String, dynamic>;
    final imageUrl = (imgJson['data'] as List).first['url'] as String;

    // 3) Retornamos la entidad con la pregunta completa
    return EmotionQuestion(
      imageUrl: imageUrl,
      options: options,
      correctIndex: correctIndex,
    );
  }
}
