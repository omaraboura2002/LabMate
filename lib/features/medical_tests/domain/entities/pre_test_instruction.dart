class PreTestInstruction {
  const PreTestInstruction({
    required this.id,
    required this.testId,
    required this.fastingRequired,
    required this.fastingDurationHours,
    required this.sampleType,
    required this.instructions,
  });

  final String id;
  final String testId;
  final bool fastingRequired;
  final int fastingDurationHours;
  final String sampleType;
  final List<String> instructions;

  factory PreTestInstruction.fromMap(String id, Map<String, dynamic> map) {
    return PreTestInstruction(
      id: id,
      testId: (map['testId'] as String?) ?? '',
      fastingRequired: (map['fastingRequired'] as bool?) ?? false,
      fastingDurationHours: (map['fastingDurationHours'] as num?)?.toInt() ?? 0,
      sampleType: (map['sampleType'] as String?) ?? '',
      instructions: ((map['instructions'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
