import 'dart:convert';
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
              Devuélveme **cinco** situaciones diferentes, cada una con este formato JSON (sin texto extra):
              Cada una tiene que ser una situación breve diferente con una pregunte con enfoque diferente tambien, por ejemplo: “Tu hermanito rompió tu dibujo, ¿qué le podrías decir?”.
              Luego devuelve EXACTAMENTE 3 OPCIONES DE RESPUESTA en un orden aleatorio (cada una de máximo 3–4 palabras) con estas características, NO TIENEN QUE ESTAR EN ESE ORDEN, REVUELVELAS EN CADA UNA QUE HAGAS:
              Una respuesta NEGATIVA (rechazo suave).
              Una respuesta AMABLE y EDUCATIVA (agradecimiento o petición de disculpa).
              Una respuesta DIVERTIDA o SORPRENDENTE (fuera de contexto).
              Marca con `answerIndex` la opción más amable.
              RESPONDE SOLO EN JSON con este formato y REVUELVE EL ORDEN RESPUESTAS EN CADA SITUACION QUE ESTE EN UN LUGAR DIFERENTE, sin nada más ni texto extra:

              {
                "prompt": "…",
                "options": ["…", "…", "…"],
                "answerIndex": X
              }
            '''
          }
        ],
        'max_tokens': 600,
        'temperature': 0.9,
      }),
    );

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
