import '../../../medical_tests/domain/entities/medical_test_reference.dart';

class LabExpertTestDraft {
  const LabExpertTestDraft({
    this.id,
    required this.name,
    required this.category,
    required this.sampleType,
    required this.unit,
    required this.fastingRequired,
    required this.fastingHours,
    required this.preparationInstructions,
    required this.foodRestrictions,
    required this.medicationRestrictions,
    required this.otherRestrictions,
    required this.normalMin,
    required this.normalMax,
    required this.criticalLow,
    required this.criticalHigh,
    required this.lowExplanation,
    required this.highExplanation,
    required this.dietAdvice,
    required this.physicalActivityAdvice,
    required this.generalLifestyleAdvice,
    required this.active,
    required this.isPanelTest,
  });

  final String? id;
  final String name;
  final String category;
  final String sampleType;
  final String unit;
  final bool fastingRequired;
  final int fastingHours;
  final List<String> preparationInstructions;
  final List<String> foodRestrictions;
  final List<String> medicationRestrictions;
  final List<String> otherRestrictions;
  final double? normalMin;
  final double? normalMax;
  final double? criticalLow;
  final double? criticalHigh;
  final String lowExplanation;
  final String highExplanation;
  final List<String> dietAdvice;
  final List<String> physicalActivityAdvice;
  final List<String> generalLifestyleAdvice;
  final bool active;
  final bool isPanelTest;

  LabExpertTestDraft copyWith({
    String? id,
    String? name,
    String? category,
    String? sampleType,
    String? unit,
    bool? fastingRequired,
    int? fastingHours,
    List<String>? preparationInstructions,
    List<String>? foodRestrictions,
    List<String>? medicationRestrictions,
    List<String>? otherRestrictions,
    double? normalMin,
    double? normalMax,
    double? criticalLow,
    double? criticalHigh,
    String? lowExplanation,
    String? highExplanation,
    List<String>? dietAdvice,
    List<String>? physicalActivityAdvice,
    List<String>? generalLifestyleAdvice,
    bool? active,
    bool? isPanelTest,
  }) {
    return LabExpertTestDraft(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      sampleType: sampleType ?? this.sampleType,
      unit: unit ?? this.unit,
      fastingRequired: fastingRequired ?? this.fastingRequired,
      fastingHours: fastingHours ?? this.fastingHours,
      preparationInstructions:
          preparationInstructions ?? this.preparationInstructions,
      foodRestrictions: foodRestrictions ?? this.foodRestrictions,
      medicationRestrictions:
          medicationRestrictions ?? this.medicationRestrictions,
      otherRestrictions: otherRestrictions ?? this.otherRestrictions,
      normalMin: normalMin ?? this.normalMin,
      normalMax: normalMax ?? this.normalMax,
      criticalLow: criticalLow ?? this.criticalLow,
      criticalHigh: criticalHigh ?? this.criticalHigh,
      lowExplanation: lowExplanation ?? this.lowExplanation,
      highExplanation: highExplanation ?? this.highExplanation,
      dietAdvice: dietAdvice ?? this.dietAdvice,
      physicalActivityAdvice:
          physicalActivityAdvice ?? this.physicalActivityAdvice,
      generalLifestyleAdvice:
          generalLifestyleAdvice ?? this.generalLifestyleAdvice,
      active: active ?? this.active,
      isPanelTest: isPanelTest ?? this.isPanelTest,
    );
  }

  factory LabExpertTestDraft.empty() {
    return const LabExpertTestDraft(
      name: '',
      category: '',
      sampleType: '',
      unit: '',
      fastingRequired: false,
      fastingHours: 0,
      preparationInstructions: <String>[],
      foodRestrictions: <String>[],
      medicationRestrictions: <String>[],
      otherRestrictions: <String>[],
      normalMin: null,
      normalMax: null,
      criticalLow: null,
      criticalHigh: null,
      lowExplanation: '',
      highExplanation: '',
      dietAdvice: <String>[],
      physicalActivityAdvice: <String>[],
      generalLifestyleAdvice: <String>[],
      active: true,
      isPanelTest: false,
    );
  }

  factory LabExpertTestDraft.fromReference(MedicalTestReference reference) {
    final range = reference.referenceRange;
    final threshold = reference.criticalThreshold;

    return LabExpertTestDraft(
      id: reference.test.id,
      name: reference.test.name,
      category: reference.test.category,
      sampleType: reference.test.sampleType,
      unit: reference.test.unit,
      fastingRequired: reference.preTestInstruction.fastingRequired,
      fastingHours: reference.preTestInstruction.fastingDurationHours,
      preparationInstructions: reference.preTestInstruction.instructions,
      foodRestrictions: reference.restriction.foodRestrictions,
      medicationRestrictions: reference.restriction.medicationRestrictions,
      otherRestrictions: reference.restriction.otherRestrictions,
      normalMin: range.low,
      normalMax: range.high,
      criticalLow: threshold.criticalLow,
      criticalHigh: threshold.criticalHigh,
      lowExplanation: reference.simpleExplanation.lowExplanation,
      highExplanation: reference.simpleExplanation.highExplanation,
      dietAdvice: reference.lifestyleRecommendation.dietAdvice,
      physicalActivityAdvice:
          reference.lifestyleRecommendation.physicalActivityAdvice,
      generalLifestyleAdvice:
          reference.lifestyleRecommendation.generalLifestyleAdvice,
      active: reference.test.active,
      isPanelTest: range.low == null && range.high == null,
    );
  }
}
