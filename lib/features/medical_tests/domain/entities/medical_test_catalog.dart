import 'medical_test_definition.dart';

enum MedicalTestCatalogSource {
  firestore,
  merged,
  localFallback,
  empty,
}

class MedicalTestCatalog {
  const MedicalTestCatalog({
    required this.tests,
    required this.source,
    required this.firestoreCount,
    required this.localCount,
  });

  final List<MedicalTestDefinition> tests;
  final MedicalTestCatalogSource source;
  final int firestoreCount;
  final int localCount;

  bool get isUsingLocalFallback =>
      source == MedicalTestCatalogSource.localFallback;
  bool get isMerged => source == MedicalTestCatalogSource.merged;
  bool get hasFirestoreData => firestoreCount > 0;
}
