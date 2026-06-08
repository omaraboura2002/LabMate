class MedicalTestDefinition {
  const MedicalTestDefinition({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.sampleType,
    required this.fastingRequired,
    required this.fastingDurationHours,
    required this.unit,
    required this.searchKeywords,
    required this.active,
    required this.disclaimer,
  });

  final String id;
  final String name;
  final String shortName;
  final String category;
  final String sampleType;
  final bool fastingRequired;
  final int fastingDurationHours;
  final String unit;
  final List<String> searchKeywords;
  final bool active;
  final String disclaimer;

  MedicalTestDefinition copyWith({
    String? id,
    String? name,
    String? shortName,
    String? category,
    String? sampleType,
    bool? fastingRequired,
    int? fastingDurationHours,
    String? unit,
    List<String>? searchKeywords,
    bool? active,
    String? disclaimer,
  }) {
    return MedicalTestDefinition(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      category: category ?? this.category,
      sampleType: sampleType ?? this.sampleType,
      fastingRequired: fastingRequired ?? this.fastingRequired,
      fastingDurationHours:
          fastingDurationHours ?? this.fastingDurationHours,
      unit: unit ?? this.unit,
      searchKeywords: searchKeywords ?? this.searchKeywords,
      active: active ?? this.active,
      disclaimer: disclaimer ?? this.disclaimer,
    );
  }

  factory MedicalTestDefinition.fromMap(String id, Map<String, dynamic> map) {
    return MedicalTestDefinition(
      id: id,
      name: (map['name'] as String?) ?? 'Unknown Test',
      shortName: (map['shortName'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      sampleType: (map['sampleType'] as String?) ?? 'Unknown',
      fastingRequired: (map['fastingRequired'] as bool?) ?? false,
      fastingDurationHours: (map['fastingDurationHours'] as num?)?.toInt() ?? 0,
      unit: (map['unit'] as String?) ?? '',
      searchKeywords: ((map['searchKeywords'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
      active: (map['active'] as bool?) ?? true,
      disclaimer: (map['disclaimer'] as String?) ??
          'Reference information only. Not a diagnosis.',
    );
  }
}
