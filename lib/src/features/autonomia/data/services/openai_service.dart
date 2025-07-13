import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:http_parser/http_parser.dart';
import 'package:http/http.dart' as http;
import 'package:kidia/src/features/autonomia/domain/entities/therapy_activity.dart';

class OpenAIService {
  final String apiKey;
  OpenAIService(this.apiKey);

  Future<List<TherapyActivity>> generateTherapySuggestionsFromImage(
      File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final b64 = base64Encode(bytes);
    final uriData = 'data:image/${_extension(imageFile)};base64,$b64';

    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
    final headers = {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    };

    final messages = [
      {
        'role': 'system',
        'content':
            'Eres un asistente multimodal que propone actividades de autonomia muy básicas y variadas para niños con TEA (autismo), 4–8 años. Cada vez debe ser algo nuevo.'
      },
      {
        'role': 'user',
        'content': [
          {
            'type': 'text',
            'text': """
              ${'prompt'.tr()}
              Analiza detalladamente la imagen proporcionada y detecta los objetos presentes en el entorno (por ejemplo, muebles, ventanas, puertas, elementos decorativos, etc.).  
              A continuación, genera dos sugerencias de terapia ocupacional orientadas a mejorar la autonomía en pacientes con autismo, aprovechando esos objetos detectados.

              **Responde únicamente en formato JSON** con esta estructura:

              {
                "activities": [
                  {
                    "nombre": "Título corto de la actividad",
                    "descripcion": "Breve explicación de la actividad",
                    "pasos": ["Paso 1", "Paso 2", ...],
                    "detectedObjects": ["objeto1", "objeto2", ...],
                  },
                  {
                    "nombre": "...",
                    "descripcion": "...",
                    "pasos": [...],
                    "detectedObjects": [...],
                  }
                ]
              }

              No incluyas ningún otro texto fuera de ese JSON POR FAVOR!!, SOLO JSON!.
          """
          },
          {
            'type': 'image_url',
            'image_url': {'url': uriData},
          }
        ]
      }
    ];

    final body = jsonEncode({
      'model': 'gpt-4o',
      'messages': messages,
      'max_tokens': 1024,
    });

    final response = await http.post(uri, headers: headers, body: body);

    if (response.statusCode != 200) {
      throw Exception(
          'Error OpenAI: ${response.statusCode} - ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    print(decoded);
    final rawContent = decoded['choices'][0]['message']['content'] as String;
    final cleanedJson = extractJson(rawContent.trim());
    final reparsedJson = utf8.decode(latin1.encode(cleanedJson));
    final activities = jsonDecode(reparsedJson)['activities'] as List<dynamic>;
    return activities.map((e) => TherapyActivity.fromJson(e)).toList();
  }

  Future<List<TherapyActivity>> generateTherapySuggestionsFromText(
      String description) async {
    final res = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'system',
            'content':
                'Eres un asistente  que propone actividades de autonimia muy básicas y variadas para niños con TEA (autismo), 4–8 años. Cada vez debe ser algo nuevo.'
          },
          {
            'role': 'user',
            'content': '''
              ${'prompt'.tr()}
              A continuación te doy una descripción del espacio donde el paciente realizará la actividad:
                
                "$description"

              Tu tarea es generar **dos** actividades de terapia ocupacional para mejorar la autonomía de un niño con TEA (4–8 años). Cada actividad debe ser un objeto JSON con **exactamente** estas tres propiedades:

              1. **nombre**: título breve de la actividad.  
              2. **descripcion**: explicación concisa de la actividad.  
              3. **pasos**: lista de al menos dos pasos a seguir.

              **Solo** devuelve un **array JSON** con las dos actividades, sin texto adicional, sin Markdown, sin comentarios, ni comillas invertidas.  

              Ejemplo de salida (respeta este formato):

              [
                {
                  "nombre": "Actividad A",
                  "descripcion": "Descripción breve de la actividad A",
                  "pasos": ["Paso 1", "Paso 2", (los pasos que creas necesarios para completar la actividad)...]
                },
                {
                  "nombre": "Actividad B",
                  "descripcion": "Descripción breve de la actividad B",
                  "pasos": ["Paso 1", "Paso 2", (los pasos que creas necesarios para completar la actividad)...]
                }
              ]
            '''
          },
        ],
        'temperature': 0.8,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Error OpenAI: ${res.statusCode}');
    }

    final decoded =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final raw =
        (decoded['choices'] as List).first['message']['content'] as String;
    final jsonList = jsonDecode(raw.trim()) as List<dynamic>;
    return jsonList.map((e) => TherapyActivity.fromJson(e)).toList();
  }
}

String extractJson(String text) {
  final regex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```', multiLine: true);
  final match = regex.firstMatch(text);
  if (match != null) {
    return match.group(1)!.trim();
  }
  return text;
}

String _extension(File f) {
  final ext = f.path.split('.').last.toLowerCase();
  if (ext == 'png') return 'png';
  return 'jpeg';
}
