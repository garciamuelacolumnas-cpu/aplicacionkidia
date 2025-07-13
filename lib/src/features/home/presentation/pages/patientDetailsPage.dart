import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

class PatientDetailsPage extends StatelessWidget {
  final String name;
  final String birthDate;
  final String tutorName;
  final String accountCreated;
  final List<Map<String, dynamic>> progressData;

  PatientDetailsPage({
    super.key,
    required this.name,
    required this.birthDate,
    required this.tutorName,
    required this.accountCreated,
    required this.progressData,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> myData = (name == "Isaac Soto")
        ? [
            {'area': 'Autonomy', 'score': 40}, // 40%
            {'area': 'Educational', 'score': 60}, // 60%
            {'area': 'Language', 'score': 15}, // sólo 5%, urgencia
            {'area': 'Emotions', 'score': 35}, // 35%
            {'area': 'Comprehension', 'score': 50}, // 80%
            {'area': 'Communication', 'score': 70}, // 20%
          ]
        : (name == "Rodrigo Hernández")
            ? [
                {'area': 'Autonomy', 'score': 95}, // 95%
                {'area': 'Educational', 'score': 50}, // 50%
                {'area': 'Language', 'score': 60}, // 60%
                {'area': 'Emotions', 'score': 25}, // sólo 25%, foco aquí
                {'area': 'Comprehension', 'score': 85}, // 85%
                {'area': 'Communication', 'score': 40}, // 40%
              ]
            : [];
    final colors = [
      Colors.teal, // Autonomía
      Colors.green, // Educacional
      Colors.blue, // Lenguaje
      Colors.red, // Emociones
      Colors.orange, // Comprensión
      Colors.amber, // Comunicación
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Color(0xFF2E7D32),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🟢 Avatar y Nombre
            Row(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundImage:
                      AssetImage('assets/images/profile/avatar_default.jpg'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      Text("Tutor: $tutorName",
                          style: const TextStyle(
                              fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🟢 Información personal
            _buildInfoRow("Date of birth", birthDate),
            _buildInfoRow("Account created on", accountCreated),

            // 🔹 Condición médica
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF2E7D32), width: 1.5),
              ),
              child: Row(
                children: const [
                  Icon(Icons.medical_services,
                      color: Color(0xFF2E7D32), size: 20),
                  SizedBox(width: 10),
                  Text(
                    "Condition: Autism Level 2",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Sección de Gráfica de Desempeño
            const Text(
              "Patient Performance Last Week",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 320, // Gráfica más grande
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final name = myData[group.x.toInt()]['area'] as String;
                        return BarTooltipItem(
                          '$name\n${rod.toY.toInt()}%',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey.withOpacity(0.3),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text("Usage (%)"),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          "${value.toInt()}%",
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text("Area"),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 70,
                        getTitlesWidget: (value, meta) {
                          final area = myData[value.toInt()]['area'] as String;
                          return SideTitleWidget(
                            space: 25, // espacio entre eje y título
                            meta: meta,
                            child: Row(
                              children: [
                                Transform.rotate(
                                  angle: -math.pi / 4, // rota –45 grados
                                  child: Text(
                                    area,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 50)
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: myData.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final score = (entry.value['score'] as num).toDouble();
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: score,
                          color: colors[idx],
                          width: 20,
                          borderRadius: BorderRadius.circular(2),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 100,
                            color: Colors.grey.withOpacity(0.15),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Cuadro de Notas o Comentarios
            const Text(
              "Specialist Notes",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF2E7D32), width: 1.5),
              ),
              child: const TextField(
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Write observations or notes here...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          Text(value, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
