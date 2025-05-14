import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';
import '../../domain/entities/communication_question.dart';

class AICommunicationService {
  final String apiKey;
  AICommunicationService(this.apiKey);

  Future<CommunicationQuestion> generateQuestion() async {
    final res = await http.post(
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
                'Eres un asistente que propone situaciones de comunicación muy básicas para niños con TEA (autismo).'
          },
          {
            'role': 'user',
            'content': '''
              Crea una situación BREVE (una sola frase) diferente cada vez, por ejemplo: “Tu amigo te ofrece ayuda con la tarea, ¿Que podrías decir para pedirlo de forma amable?”.  
              Después devuelve 3 opciones de respuesta (cada una máximo 3–4 palabras), e indica con `answerIndex` cuál es la más amable.  
              Responde SOLO en JSON con este formato, sin texto adicional:

              {
                "prompt": "…",
                "options": ["…", "…", "…"],
                "answerIndex": X
              }
            '''
          }
        ],
        'max_tokens': 100,
        'temperature': 0.5,
      }),
    );
    if (res.statusCode != 200) throw Exception('OpenAI chat error');

    // **USAR UTF8** al decodificar
    final decodedBody =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final raw =
        (decodedBody['choices'] as List).first['message']['content'] as String;

    // Extrae JSON tal y como antes (o bien objeto standard)
    final trimmed = raw.trim();
    dynamic data;
    if (trimmed.startsWith('{')) {
      data = jsonDecode(trimmed);
    } else {
      data = extractValidJson(trimmed);
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Formato JSON inesperado: $raw');
    }

    final prompt = data['prompt'] as String;
    final options = List<String>.from(data['options'] as List<dynamic>);
    final correctIdx = data['answerIndex'] as int;

    return CommunicationQuestion(
      prompt: prompt,
      options: options,
      correctIndex: correctIdx,
    );
  }
}
