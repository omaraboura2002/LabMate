import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../medical_tests/application/medical_reference_providers.dart';
import '../../medical_tests/domain/entities/medical_test_catalog.dart';
import '../data/repositories/lab_expert_repository.dart';

final labExpertRepositoryProvider = Provider<LabExpertRepository>((ref) {
  return LabExpertRepository();
});

final labExpertMedicalTestsProvider =
    FutureProvider.autoDispose<MedicalTestCatalog>((ref) {
  return ref.watch(medicalTestCatalogProvider(true).future);
});
