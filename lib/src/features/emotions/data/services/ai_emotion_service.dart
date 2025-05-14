// lib/src/features/emotions/data/services/ai_emotion_service.dart

import 'dart:convert';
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
        'model': 'gpt-3.5-turbo',
        'messages': [
          {
            'role': 'system',
            'content':
                'Eres un asistente que genera preguntas de reconocimiento de emociones para niños con TEA.'
          },
          {
            'role': 'user',
            'content':
                'Devuélveme **tres** emociones básicas distintas (por ejemplo: Feliz, Enojado, Asombrado, Aburrido, Triste, Cansado, Asustado, (mas emociones primarias)…), dirigidas a niños de 4‑8 años.  ▶️ **Triste**, **Cansado** y **Asustado** deben aparecer _como máximo_ en **una** de las tres opciones, y no repetirse en todas las ejecuciones. Devuélvelo en JSON con este formato (solo el JSON, sin texto adicional):'
                    '{"options":["Enojado","Sorprendido","Feliz"],"answerIndex":0}'
          }
        ],
        'max_tokens': 100,
        'temperature': 0.8,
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
        'model': 'dall-e-2',
        'prompt': 'A bust‑shot (chest‑up) portrait of a person clearly expressing “${options[correctIndex]}”, '
            'photo‑realistic style (not cartoon), friendly and approachable look, '
            'warm natural lighting, vibrant yet balanced colors, '
            'softly blurred simple background, rectangle vertical format, no text',
        'n': 1,
        'size': '512x512',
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
