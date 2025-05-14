class ComprehensionQuestion {
  final String prompt;
  final String imageUrl;
  final List<String> options;
  final int correctIndex;
  ComprehensionQuestion({
    required this.prompt,
    required this.imageUrl,
    required this.options,
    required this.correctIndex,
  });
}
