import 'critical_threshold.dart';
import 'lifestyle_recommendation.dart';
import 'medical_test_definition.dart';
import 'pre_test_instruction.dart';
import 'reference_range.dart';
import 'simple_explanation.dart';
import 'test_restriction.dart';

class MedicalTestReference {
  const MedicalTestReference({
    required this.test,
    required this.referenceRange,
    required this.criticalThreshold,
    required this.preTestInstruction,
    required this.restriction,
    required this.simpleExplanation,
    required this.lifestyleRecommendation,
  });

  final MedicalTestDefinition test;
  final ReferenceRange referenceRange;
  final CriticalThreshold criticalThreshold;
  final PreTestInstruction preTestInstruction;
  final TestRestriction restriction;
  final SimpleExplanation simpleExplanation;
  final LifestyleRecommendation lifestyleRecommendation;
}
