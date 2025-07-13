// lib/src/features/emotions/data/services/ai_emotion_service.dart

import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';
import 'package:kidia/src/features/comprehension/domain/entities/comprehension_question.dart';

class AIComprehensionService {
  final String apiKey;

  AIComprehensionService(this.apiKey);

  /// Genera una pregunta emocional con 3 opciones y una imagen.
  Future<ComprehensionQuestion> generateQuestion() async {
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
            'content':
                '${'prompt'.tr()} Eres un asistente que crea situaciones muy sencillas y preguntas de comprensión para niños con TEA, 4–8 años.'
          },
          {
            'role': 'user',
            'content': '${'prompt'.tr()}'
                ' 1) Genera **una sola frase** que describa un escenario muy básico (por ejemplo: "Un niño sostiene una pelota roja en el patio").\n'
                '2) Luego crea **una pregunta** breve sobre ese escenario (por ejemplo: "¿De qué color es la pelota?").\n'
                '3) Proporciona **tres opciones** de respuesta (máx. 2–3 palabras cada una) y marca la correcta con `answerIndex`.\n'
                'Devuélvelo **solo** en JSON con este formato:\n'
                '{"scenario": "Un niño sostiene una pelota roja en el patio", "prompt": "¿De qué color es la pelota?", "options": ["Roja","Azul","Verde"], "answerIndex": 0}'
                '${'prompt'.tr()}'
          }
        ],
        'max_tokens': 150,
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
    final dynamic prompt = data['prompt'];
    final dynamic scenario = data['scenario'];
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
        'prompt': 'Create a simple 2D animated-style scene illustrating: "$scenario". '
            'Clean lines, flat vibrant colors, minimal shading, friendly look, '
            'landscape format (1024x1024), plain softly blurred background, no text.',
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
    return ComprehensionQuestion(
      prompt: prompt,
      imageUrl: imageUrl,
      options: options,
      correctIndex: correctIndex,
    );
  }
}
