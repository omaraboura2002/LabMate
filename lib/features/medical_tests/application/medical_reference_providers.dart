import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/firestore_medical_reference_repository.dart';
import '../data/services/medical_reference_firestore_service.dart';
import '../data/services/medical_reference_local_service.dart';
import '../domain/entities/medical_test_catalog.dart';
import '../domain/entities/medical_test_definition.dart';
import '../domain/entities/medical_test_reference.dart';
import '../domain/repositories/medical_reference_repository.dart';

final medicalReferenceFirestoreServiceProvider =
    Provider<MedicalReferenceFirestoreService>((ref) {
  return MedicalReferenceFirestoreService();
});

final medicalReferenceLocalServiceProvider =
    Provider<MedicalReferenceLocalService>((ref) {
  return MedicalReferenceLocalService();
});

final medicalReferenceRepositoryProvider =
    Provider<MedicalReferenceRepository>((ref) {
  return FirestoreMedicalReferenceRepository(
    firestoreService: ref.watch(medicalReferenceFirestoreServiceProvider),
    localService: ref.watch(medicalReferenceLocalServiceProvider),
  );
});

final medicalTestsProvider = FutureProvider<List<MedicalTestDefinition>>((ref) {
  return ref
      .watch(medicalReferenceRepositoryProvider)
      .fetchMedicalTests(includeInactive: false);
});

final medicalTestCatalogProvider =
    FutureProvider.family<MedicalTestCatalog, bool>((ref, includeInactive) {
  return ref
      .watch(medicalReferenceRepositoryProvider)
      .fetchMedicalTestsCatalog(includeInactive: includeInactive);
});

final medicalTestReferenceProvider =
    FutureProvider.family<MedicalTestReference?, String>((ref, testId) {
  return ref
      .watch(medicalReferenceRepositoryProvider)
      .fetchMedicalTestReference(testId);
});

final medicalTestReferencesProvider =
    FutureProvider<Map<String, MedicalTestReference>>((ref) async {
  debugPrint('medicalTestReferencesProvider: loading references map...');
  final repository = ref.watch(medicalReferenceRepositoryProvider);
  final tests = await ref.watch(medicalTestsProvider.future);

  final entries = await Future.wait(
    tests.map((test) async {
      final reference = await repository.fetchMedicalTestReference(test.id);
      return MapEntry(test.id, reference);
    }),
  );

  final result = <String, MedicalTestReference>{};
  for (final entry in entries) {
    if (entry.value != null) {
      result[entry.key] = entry.value!;
    }
  }
  debugPrint(
    'medicalTestReferencesProvider: loaded ${result.length} references.',
  );
  return result;
});
