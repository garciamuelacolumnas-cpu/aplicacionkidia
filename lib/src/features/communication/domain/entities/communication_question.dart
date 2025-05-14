class CommunicationQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;

  CommunicationQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}
