class TestRestriction {
  const TestRestriction({
    required this.id,
    required this.testId,
    required this.foodRestrictions,
    required this.medicationRestrictions,
    required this.otherRestrictions,
  });

  final String id;
  final String testId;
  final List<String> foodRestrictions;
  final List<String> medicationRestrictions;
  final List<String> otherRestrictions;

  factory TestRestriction.fromMap(String id, Map<String, dynamic> map) {
    return TestRestriction(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      foodRestrictions: ((map['foodRestrictions'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
      medicationRestrictions:
          ((map['medicationRestrictions'] as List?) ?? const [])
              .map((item) => item.toString())
              .toList(),
      otherRestrictions: ((map['otherRestrictions'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
