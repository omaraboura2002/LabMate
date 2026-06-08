class CriticalThreshold {
  const CriticalThreshold({
    required this.id,
    required this.testId,
    required this.criticalLow,
    required this.criticalHigh,
    required this.alertMessage,
    required this.unit,
  });

  final String id;
  final String testId;
  final double? criticalLow;
  final double? criticalHigh;
  final String alertMessage;
  final String unit;

  factory CriticalThreshold.fromMap(String id, Map<String, dynamic> map) {
    return CriticalThreshold(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      criticalLow: (map['criticalLow'] as num?)?.toDouble(),
      criticalHigh: (map['criticalHigh'] as num?)?.toDouble(),
      alertMessage: (map['alertMessage'] as String?) ?? '',
      unit: (map['unit'] as String?) ?? '',
    );
  }
}
