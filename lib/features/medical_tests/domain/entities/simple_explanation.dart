class SimpleExplanation {
  const SimpleExplanation({
    required this.id,
    required this.testId,
    required this.lowExplanation,
    required this.highExplanation,
    required this.generalExplanation,
    required this.disclaimer,
  });

  final String id;
  final String testId;
  final String lowExplanation;
  final String highExplanation;
  final String generalExplanation;
  final String disclaimer;

  factory SimpleExplanation.fromMap(String id, Map<String, dynamic> map) {
    return SimpleExplanation(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      lowExplanation: (map['lowExplanation'] as String?) ?? '',
      highExplanation: (map['highExplanation'] as String?) ?? '',
      generalExplanation: (map['generalExplanation'] as String?) ?? '',
      disclaimer: (map['disclaimer'] as String?) ??
          'Educational information only. Not a diagnosis.',
    );
  }
}
