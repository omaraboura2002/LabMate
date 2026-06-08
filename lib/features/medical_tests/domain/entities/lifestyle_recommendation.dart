class LifestyleRecommendation {
  const LifestyleRecommendation({
    required this.id,
    required this.testId,
    required this.dietAdvice,
    required this.physicalActivityAdvice,
    required this.generalLifestyleAdvice,
    required this.disclaimer,
  });

  final String id;
  final String testId;
  final List<String> dietAdvice;
  final List<String> physicalActivityAdvice;
  final List<String> generalLifestyleAdvice;
  final String disclaimer;

  factory LifestyleRecommendation.fromMap(String id, Map<String, dynamic> map) {
    return LifestyleRecommendation(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      dietAdvice: ((map['dietAdvice'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
      physicalActivityAdvice:
          ((map['physicalActivityAdvice'] as List?) ?? const [])
              .map((item) => item.toString())
              .toList(),
      generalLifestyleAdvice:
          ((map['generalLifestyleAdvice'] as List?) ?? const [])
              .map((item) => item.toString())
              .toList(),
      disclaimer: (map['disclaimer'] as String?) ??
          'General wellness guidance only. Not a diagnosis or treatment plan.',
    );
  }
}
