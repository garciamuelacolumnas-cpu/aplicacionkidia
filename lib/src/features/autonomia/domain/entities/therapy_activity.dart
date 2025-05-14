class TherapyActivity {
  final String name;
  final String description;
  final List<String> steps;

  TherapyActivity({
    required this.name,
    required this.description,
    required this.steps,
  });

  factory TherapyActivity.fromJson(Map<String, dynamic> json) {
    return TherapyActivity(
      name: json['nombre'] as String,
      description: json['descripcion'] as String,
      steps: List<String>.from(json['pasos'] as List),
    );
  }
}
