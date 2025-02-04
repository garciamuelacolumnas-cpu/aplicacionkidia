import 'dart:convert';

List extractValidJson(String response) {
  final jsonRegex = RegExp(r'\[.*\]', dotAll: true);
  final match = jsonRegex.firstMatch(response);

  if (match != null) {
    final jsonString = match.group(0);
    return jsonDecode(jsonString!) as List<dynamic>;
  } else {
    throw const FormatException(
        "No se pudo encontrar JSON válido en la respuesta.");
  }
}
