class OpenAIService {
  final String apiKey;

  OpenAIService(this.apiKey);

  // Método que genera sugerencias de terapia a partir de un prompt.
  // Devuelve un JSON decodificado (se espera que sea un array de actividades).
  Future<List<dynamic>> generateTherapySuggestions(String prompt) async {
    // Aquí colocarías la lógica para comunicarte con la API de OpenAI.
    // Por simplicidad, se muestra un ejemplo simulando una respuesta.
    // En producción, usa http y las credenciales correspondientes.
    await Future.delayed(const Duration(seconds: 2));
    // Simulación de respuesta en formato JSON:
    return [
      {
        "nombre": "Actividad 1",
        "descripcion": "Descripción breve de actividad 1",
        "pasos": ["Paso 1", "Paso 2"]
      },
      {
        "nombre": "Actividad 2",
        "descripcion": "Descripción breve de actividad 2",
        "pasos": ["Paso 1", "Paso 2"]
      }
    ];
  }
}
