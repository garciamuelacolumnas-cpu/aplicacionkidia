import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:kidia/src/core/utils/json_parser.dart';

class OpenAIService {
  final String apiKey;

  OpenAIService(this.apiKey);

  Future<List> generateTherapySuggestions(String prompt,
      {bool useGpt4 = false}) async {
    const String apiUrl = "https://api.openai.com/v1/chat/completions";

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {
            "role": "system",
            "content":
                "In this languaje ${'prompt'.tr()} now, You are an expert in occupational therapy for patients with autism."
          },
          {
            "role": "user",
            "content":
                '${'prompt'.tr()}, Answer with the indicated languaje the following prompt: $prompt'
          }
        ],
        "max_tokens": 500,
        "temperature": 0.9,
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
