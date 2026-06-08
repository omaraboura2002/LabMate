import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/interpreted_test_result.dart';
import '../domain/entities/medical_test_reference.dart';

class LabResultInterpreter {
  const LabResultInterpreter();

  InterpretedTestResult interpret({
    required MedicalTestReference reference,
    required double enteredValue,
  }) {
    final range = reference.referenceRange;
    final threshold = reference.criticalThreshold;
    final explanation = reference.simpleExplanation;
    final recommendation = reference.lifestyleRecommendation;

    final hasNumericRange = range.low != null || range.high != null;
    final classification = !hasNumericRange
        ? TestResultClassification.unavailable
        : _classify(enteredValue, low: range.low, high: range.high);

    final isCritical = _isCritical(
      enteredValue,
      criticalLow: threshold.criticalLow,
      criticalHigh: threshold.criticalHigh,
    );

    final explanationText = switch (classification) {
      TestResultClassification.low => explanation.lowExplanation,
      TestResultClassification.high => explanation.highExplanation,
      TestResultClassification.normal => explanation.generalExplanation,
      TestResultClassification.unavailable => explanation.generalExplanation,
    };

    return InterpretedTestResult(
      enteredValue: enteredValue,
      classification: classification,
      isCritical: isCritical,
      explanation: explanationText,
      alertMessage: isCritical && threshold.alertMessage.isNotEmpty
          ? threshold.alertMessage
          : null,
      dietAdvice: recommendation.dietAdvice,
      physicalActivityAdvice: recommendation.physicalActivityAdvice,
      generalLifestyleAdvice: recommendation.generalLifestyleAdvice,
      disclaimer: explanation.disclaimer,
    );
  }

  TestResultClassification _classify(
    double value, {
    required double? low,
    required double? high,
  }) {
    if (low != null && value < low) {
      return TestResultClassification.low;
    }
    if (high != null && value > high) {
      return TestResultClassification.high;
    }
    return TestResultClassification.normal;
  }

  bool _isCritical(
    double value, {
    required double? criticalLow,
    required double? criticalHigh,
  }) {
    if (criticalLow != null && value <= criticalLow) {
      return true;
    }
    if (criticalHigh != null && value >= criticalHigh) {
      return true;
    }
    return false;
  }
}

final labResultInterpreterProvider = Provider<LabResultInterpreter>((ref) {
  return const LabResultInterpreter();
});
