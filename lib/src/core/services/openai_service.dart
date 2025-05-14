import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';

class OpenAIService {
  final String apiKey;

  OpenAIService(this.apiKey);

  Future<List> generateTherapySuggestions(String prompt,
      {bool useGpt4 = false}) async {
    const String apiUrl = "https://api.openai.com/v1/chat/completions";

    final String model = useGpt4 ? "gpt-3.5-turbo" : "gpt-4o-mini";

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        "model": model,
        "messages": [
          {
            "role": "system",
            "content":
                "Eres un experto en terapia ocupacional para pacientes con autismo."
          },
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 500,
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData =
          jsonDecode(utf8.decode(response.bodyBytes));
      final rawText = responseData['choices'][0]['message']['content'];
      return extractValidJson(rawText.trim());
    } else {
      throw Exception(
          "Error al obtener la respuesta de OpenAI: ${utf8.decode(response.bodyBytes)}");
    }
  }
}
