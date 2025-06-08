class TherapyActivity {
  final String nombre;
  final String descripcion;
  final List<String> pasos;
  final List<String>? detectedObjects;

  TherapyActivity({
    required this.nombre,
    required this.descripcion,
    required this.pasos,
    this.detectedObjects,
  });

  factory TherapyActivity.fromJson(Map<String, dynamic> json) {
    return TherapyActivity(
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String,
      pasos: List<String>.from(json['pasos'] as List),
      detectedObjects: (json['detectedObjects'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }
}
