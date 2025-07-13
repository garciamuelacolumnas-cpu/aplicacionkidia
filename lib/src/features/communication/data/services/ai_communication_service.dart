import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';
import '../../domain/entities/communication_question.dart';

class AICommunicationService {
  final String apiKey;
  AICommunicationService(this.apiKey);

  Future<List<CommunicationQuestion>> generateQuestions() async {
    final res = await http.post(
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
                'Eres un asistente que propone situaciones de comunicación muy básicas y variadas para niños con TEA (autismo), 4–8 años. Cada vez debe ser algo nuevo.'
          },
          {
            'role': 'user',
            'content': '''
              ${'prompt'.tr()}
              Devuélveme cinco situaciones diferentes **en un único array JSON**, sin ningún texto extra ni backticks. Cada elemento del array debe ser un objeto con estas tres propiedades:

              - "prompt": el enunciado de la situación.
              - "options": un array con exactamente 3 strings (cada opción de máximo 3–4 palabras) en orden aleatorio:
                1. Una respuesta negativa (rechazo suave).
                2. Una respuesta amable y educativa (agradecimiento o disculpa).
                3. Una respuesta divertida o sorprendente.
              - "answerIndex": el índice (0–2) de la opción más amable.

              Ejemplo de formato de salida:
              [
                {
                  "prompt": "Your friend took your toy without asking, what would you say?",
                  "options": ["No, it's mine!", "Okay, let's share!", "I can fly like a bird!"],
                  "answerIndex": 1
                },
                {
                  "prompt": "Your sibling spilled juice on your drawing, how do you react?",
                  "options": ["Oops, not my fault.", "It's okay, let's clean up.", "Juice party time!"],
                  "answerIndex": 1
                },
                // tres objetos más...
              ]
              '''
          }
        ],
        'max_tokens': 700,
        'temperature': 0.9,
      }),
    );
    print(res.body);
    if (res.statusCode != 200) {
      throw Exception('OpenAI chat error: HTTP ${res.statusCode}');
    }

    final decoded =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final raw =
        (decoded['choices'] as List).first['message']['content'] as String;
    final jsonList = jsonDecode(raw.trim()) as List<dynamic>;

    return jsonList.map((e) {
      final m = e as Map<String, dynamic>;
      return CommunicationQuestion(
        prompt: m['prompt'] as String,
        options: List<String>.from(m['options']),
        correctIndex: m['answerIndex'] as int,
      );
    }).toList();
  }
}
