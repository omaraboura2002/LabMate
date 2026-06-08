enum TestResultClassification { low, normal, high, unavailable }

class InterpretedTestResult {
  const InterpretedTestResult({
    required this.enteredValue,
    required this.classification,
    required this.isCritical,
    required this.explanation,
    required this.alertMessage,
    required this.dietAdvice,
    required this.physicalActivityAdvice,
    required this.generalLifestyleAdvice,
    required this.disclaimer,
  });

  final double enteredValue;
  final TestResultClassification classification;
  final bool isCritical;
  final String explanation;
  final String? alertMessage;
  final List<String> dietAdvice;
  final List<String> physicalActivityAdvice;
  final List<String> generalLifestyleAdvice;
  final String disclaimer;
}
