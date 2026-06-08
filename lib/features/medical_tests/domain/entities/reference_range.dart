class ReferenceRange {
  const ReferenceRange({
    required this.id,
    required this.testId,
    required this.audience,
    required this.low,
    required this.high,
    required this.normalText,
    required this.unit,
  });

  final String id;
  final String testId;
  final String audience;
  final double? low;
  final double? high;
  final String normalText;
  final String unit;

  factory ReferenceRange.fromMap(String id, Map<String, dynamic> map) {
    return ReferenceRange(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      audience: (map['audience'] as String?) ?? 'adult_general',
      low: (map['low'] as num?)?.toDouble(),
      high: (map['high'] as num?)?.toDouble(),
      normalText: (map['normalText'] as String?) ?? '',
      unit: (map['unit'] as String?) ?? '',
    );
  }
}
