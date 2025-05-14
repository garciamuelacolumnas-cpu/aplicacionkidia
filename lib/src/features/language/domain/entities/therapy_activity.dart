class TherapyActivity {
  final String nombre;
  final String descripcion;
  final List<String> pasos;

  TherapyActivity({
    required this.nombre,
    required this.descripcion,
    required this.pasos,
  });

  factory TherapyActivity.fromJson(Map<String, dynamic> json) {
    return TherapyActivity(
      nombre: json['nombre'] ?? "",
      descripcion: json['descripcion'] ?? "",
      pasos: (json['pasos'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "nombre": nombre,
      "descripcion": descripcion,
      "pasos": pasos,
    };
  }
}
