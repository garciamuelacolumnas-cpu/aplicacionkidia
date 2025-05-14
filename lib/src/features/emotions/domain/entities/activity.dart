class Activity {
  final String area;
  final double score;
  final int timestamp;
  Activity({required this.area, required this.score, required this.timestamp});
  Map<String, dynamic> toJson() => {
        'area': area,
        'score': score,
        'timestamp': timestamp,
      };
}
