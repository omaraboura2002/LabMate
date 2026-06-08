import '../entities/medical_test_catalog.dart';
import '../entities/medical_test_definition.dart';
import '../entities/medical_test_reference.dart';

abstract class MedicalReferenceRepository {
  Future<List<MedicalTestDefinition>> fetchMedicalTests({
    bool includeInactive = false,
  });

  Future<MedicalTestCatalog> fetchMedicalTestsCatalog({
    bool includeInactive = false,
  });

  Future<MedicalTestReference?> fetchMedicalTestReference(String testId);
}
