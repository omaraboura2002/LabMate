import 'package:cloud_firestore/cloud_firestore.dart';

class LabTest {
  const LabTest({
    required this.id,
    required this.testId,
    required this.date,
    required this.collectedAt,
    required this.name,
    required this.status,
    required this.value,
    required this.unit,
    required this.isCritical,
    required this.explanation,
    required this.dietAdvice,
    required this.physicalActivityAdvice,
    required this.generalLifestyleAdvice,
    required this.referenceLow,
    required this.referenceHigh,
    required this.sampleType,
    required this.source,
    required this.fastingRequired,
    required this.fastingDurationHours,
    required this.preparationInstructions,
    required this.foodRestrictions,
    required this.medicationRestrictions,
    required this.otherRestrictions,
  });

  final String id;
  final String testId;
  final String date;
  final DateTime? collectedAt;
  final String name;
  final String status;
  final double? value;
  final String unit;
  final bool isCritical;
  final String explanation;
  final List<String> dietAdvice;
  final List<String> physicalActivityAdvice;
  final List<String> generalLifestyleAdvice;
  final double? referenceLow;
  final double? referenceHigh;
  final String sampleType;
  final String source;
  final bool? fastingRequired;
  final int? fastingDurationHours;
  final List<String> preparationInstructions;
  final List<String> foodRestrictions;
  final List<String> medicationRestrictions;
  final List<String> otherRestrictions;

  factory LabTest.fromMap(String id, Map<String, dynamic> map) {
    final collectedAt = _toDateTime(map['collectedAt'] ?? map['date']);

    return LabTest(
      id: id,
      testId: (map['testId'] as String?) ?? id,
      date: _formatDate(collectedAt ?? map['date']),
      collectedAt: collectedAt,
      name: (map['testName'] as String?) ??
          (map['name'] as String?) ??
          'Unknown Test',
      status: (map['status'] as String?) ?? 'Unknown',
      value: (map['value'] as num?)?.toDouble(),
      unit: (map['unit'] as String?) ?? '',
      isCritical: (map['isCritical'] as bool?) ?? false,
      explanation: (map['explanation'] as String?) ?? '',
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
      referenceLow: (map['referenceLow'] as num?)?.toDouble(),
      referenceHigh: (map['referenceHigh'] as num?)?.toDouble(),
      sampleType: (map['sampleType'] as String?) ?? '',
      source: (map['source'] as String?) ?? '',
      fastingRequired: map['fastingRequired'] as bool?,
      fastingDurationHours: (map['fastingDurationHours'] as num?)?.toInt(),
      preparationInstructions:
          ((map['preparationInstructions'] as List?) ?? const [])
              .map((item) => item.toString())
              .toList(),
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

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String _formatDate(dynamic value) {
    final dateTime = value is DateTime ? value : _toDateTime(value);
    if (dateTime == null) {
      return 'Unknown date';
    }

    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '${dateTime.year}-$month-$day';
  }
}
